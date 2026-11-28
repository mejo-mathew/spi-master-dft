# Run from repository root with Cadence Genus Common UI.
if {![info exists ::env(SCL_LIB)] || ![file readable $::env(SCL_LIB)]} {
    error "Set SCL_LIB to an authorized, readable SCL180 Liberty library."
}
set_db init_hdl_search_path ./rtl
set_db target_library $::env(SCL_LIB)
read_hdl ./rtl/spi_master.v
elaborate spi_master
file mkdir reports/synthesis outputs
check_design -unresolved > reports/synthesis/check_design.rpt
read_sdc constraints/spi_master.sdc
syn_generic
syn_map
syn_opt
report_area > reports/synthesis/area_baseline.rpt
report_gates > reports/synthesis/gates_baseline.rpt
report_timing > reports/synthesis/timing_baseline.rpt
report_power > reports/synthesis/power_baseline.rpt
write_hdl > outputs/spi_master_baseline_netlist.v
exit
