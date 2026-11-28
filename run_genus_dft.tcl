# Portable adaptation of the submitted Genus DFT Tcl script.
if {![info exists ::env(SCL_ATPG_MODEL)] || ![file readable $::env(SCL_ATPG_MODEL)]} {
    error "Set SCL_ATPG_MODEL to the authorized, readable ATPG Verilog model."
}
# Run from repository root with Cadence Genus Common UI.
if {![info exists ::env(SCL_LIB)] || ![file readable $::env(SCL_LIB)]} {
    error "Set SCL_LIB to an authorized, readable SCL180 Liberty library."
}
set_db init_hdl_search_path ./rtl
set_db target_library $::env(SCL_LIB)
read_hdl ./rtl/spi_master.v
elaborate spi_master
file mkdir reports/dft outputs
check_design -unresolved > reports/dft/check_design_dft.rpt

read_sdc constraints/spi_master.sdc

# --- 1. DFT Setup & Pre-Synthesis Rule Check ---
set_db dft_scan_style muxed_scan
set_db dft_prefix DFT_
define_shift_enable -name SE -active high -create_port SE

check_dft_rules > reports/dft/dft_rules_pre.rpt
report_scan_registers > reports/dft/dft_registers_pre.rpt

# --- 2. Scan-Mapped Synthesis & Scan Chain Insertion ---
syn_generic
syn_map
syn_opt

define_scan_chain -name top_chain -sdi scan_in -sdo scan_out -shift_enable SE -create_ports
connect_scan_chains -auto_create_chains
syn_opt -incremental

# --- 3. Post-DFT Verification & Reports ---
check_dft_rules    > reports/dft/dft_rules_post.rpt
report_scan_chains > reports/dft/scan_chains.rpt
report_area        > reports/dft/area_dft.rpt
report_gates       > reports/dft/gates_dft.rpt
report_timing      > reports/dft/timing_dft.rpt
report_power       > reports/dft/power_dft.rpt

# --- 4. Export Netlist, DB (for GUI), & Modus ATPG Kit ---
write_hdl     > outputs/spi_master_dft_netlist.v
write_sdc     > outputs/spi_master_dft.sdc
write_scandef > outputs/spi_master.scandef
write_db -to_file outputs/spi_master_dft.db

set atpg_lib [file normalize $::env(SCL_ATPG_MODEL)]
write_dft_atpg -library $atpg_lib -directory outputs/modus_atpg
exit
