`timescale 1ns / 1ps

module spi_master #(
    parameter DATA_WIDTH = 8
)(
    input  wire                    clk,      // System clock
    input  wire                    rst_n,    // Active-low asynchronous reset
    input  wire [DATA_WIDTH-1:0]   tx_data,  // Parallel data to transmit
    input  wire                    start,    // Trigger to start transaction
    input  wire                    cpol,     // Clock Polarity (0 or 1)
    input  wire                    cpha,     // Clock Phase (0 or 1)
    input  wire [15:0]             clk_div,  // System clocks per half-SPI cycle
    
    output reg  [DATA_WIDTH-1:0]   rx_data,  // Parallel data received
    output reg                     busy,     // High while transaction is active
    output reg                     done,     // 1-cycle pulse when transfer completes
    
    output reg                     sclk,     // SPI Serial Clock
    output reg                     mosi,     // Master Out Slave In
    input  wire                    miso,     // Master In Slave Out
    output reg                     cs_n      // Chip Select (Active Low)
);

    // FSM State Declarations
    localparam IDLE     = 2'b00;
    localparam TRANSFER = 2'b01;
    localparam DONE     = 2'b10;
    
    reg [1:0]  state;
    reg [15:0] clk_cnt;
    reg [4:0]  edge_cnt; // Counts clock edges (up to 2 * DATA_WIDTH)
    
    reg [DATA_WIDTH-1:0] tx_shift;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state    <= IDLE;
            sclk     <= 1'b0;
            mosi     <= 1'b0;
            cs_n     <= 1'b1;
            rx_data  <= {DATA_WIDTH{1'b0}};
            tx_shift <= {DATA_WIDTH{1'b0}};
            clk_cnt  <= 16'd0;
            edge_cnt <= 5'd0;
            busy     <= 1'b0;
            done     <= 1'b0;
        end else begin
            done <= 1'b0; // Default: pulse low unless asserted in DONE state
            
            case (state)
                IDLE: begin
                    cs_n     <= 1'b1;
                    sclk     <= cpol; // SPI clock idles at configured polarity
                    busy     <= 1'b0;
                    clk_cnt  <= 16'd0;
                    edge_cnt <= 5'd0;
                    
                    if (start) begin
                        busy     <= 1'b1;
                        cs_n     <= 1'b0;     // Target the slave
                        tx_shift <= tx_data;
                        state    <= TRANSFER;
                        
                        // If CPHA=0, the first bit must be on MOSI before the first clock edge
                        if (cpha == 1'b0) begin
                            mosi     <= tx_data[DATA_WIDTH-1];
                            tx_shift <= {tx_data[DATA_WIDTH-2:0], 1'b0}; // Shift left
                        end
                    end
                end
                
                TRANSFER: begin
                    // Wait for the clock divider to reach the set division ratio
                    if (clk_cnt == clk_div) begin
                        clk_cnt  <= 16'd0;
                        sclk     <= ~sclk; // Toggle the SPI clock
                        edge_cnt <= edge_cnt + 1'b1;
                        
                        // Manage data shifting and sampling based on CPHA mode
                        if (cpha == 1'b0) begin
                            // CPHA 0: Sample on leading edge, shift on trailing edge
                            if (edge_cnt[0] == 1'b0) begin
                                rx_data <= {rx_data[DATA_WIDTH-2:0], miso}; // Leading edge (Sample)
                            end else begin
                                mosi     <= tx_shift[DATA_WIDTH-1];         // Trailing edge (Shift)
                                tx_shift <= {tx_shift[DATA_WIDTH-2:0], 1'b0};
                            end
                        end else begin
                            // CPHA 1: Shift on leading edge, sample on trailing edge
                            if (edge_cnt[0] == 1'b0) begin
                                mosi     <= tx_shift[DATA_WIDTH-1];         // Leading edge (Shift)
                                tx_shift <= {tx_shift[DATA_WIDTH-2:0], 1'b0};
                            end else begin
                                rx_data <= {rx_data[DATA_WIDTH-2:0], miso}; // Trailing edge (Sample)
                            end
                        end
                        
                        // Check if all edges are complete (2 edges per bit)
                        if (edge_cnt == (DATA_WIDTH * 2) - 1) begin
                            state <= DONE;
                        end
                        
                    end else begin
                        clk_cnt <= clk_cnt + 1'b1;
                    end
                end
                
                DONE: begin
                    cs_n  <= 1'b1; // Deselect slave
                    done  <= 1'b1; // Assert transaction completion
                    busy  <= 1'b0;
                    sclk  <= cpol; // Return clock to idle state
                    state <= IDLE;
                end
                
                default: state <= IDLE;
            endcase
        end
    end
endmodule