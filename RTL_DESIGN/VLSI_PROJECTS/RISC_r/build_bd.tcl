# Builds the whole system: Zynq PS + AXI GPIO loader registers + the RISC-V SoC (pynq_riscv_top).
#   vivado -mode batch -source build_bd.tcl
# Output: out/rv_soc.bit and out/rv_soc.hwh (both are needed on the board), reports in out/
set root [file dirname [file normalize [info script]]]
set part xc7z020clg400-1
file mkdir $root/out
create_project -force rv_soc $root/build/rv_soc -part $part

add_files [glob $root/rtl/*.v]
add_files -fileset constrs_1 $root/constraints/pynq_z2.xdc
update_compile_order -fileset sources_1

create_bd_design rv_bd

# ---- Zynq processing system: only M_AXI_GP0 and a 100 MHz PL clock are needed
set ps7 [create_bd_cell -type ip -vlnv xilinx.com:ip:processing_system7:* ps7]
set_property -dict [list CONFIG.PCW_USE_M_AXI_GP0 {1} CONFIG.PCW_FPGA0_PERIPHERAL_FREQMHZ {100}] $ps7
make_bd_intf_pins_external -name DDR      [get_bd_intf_pins ps7/DDR]
make_bd_intf_pins_external -name FIXED_IO [get_bd_intf_pins ps7/FIXED_IO]

# ---- two AXI GPIO blocks used as the PS -> PL mailbox
set gd [create_bd_cell -type ip -vlnv xilinx.com:ip:axi_gpio:* axi_gpio_data]
set_property -dict [list CONFIG.C_GPIO_WIDTH {32} CONFIG.C_ALL_OUTPUTS {1}] $gd
set gc [create_bd_cell -type ip -vlnv xilinx.com:ip:axi_gpio:* axi_gpio_ctl]
set_property -dict [list CONFIG.C_GPIO_WIDTH {32} CONFIG.C_ALL_OUTPUTS {1} \
    CONFIG.C_IS_DUAL {1} CONFIG.C_GPIO2_WIDTH {32} CONFIG.C_ALL_INPUTS_2 {1}] $gc

set ic [create_bd_cell -type ip -vlnv xilinx.com:ip:axi_interconnect:* axi_ic]
set_property CONFIG.NUM_MI {2} $ic
set rst [create_bd_cell -type ip -vlnv xilinx.com:ip:proc_sys_reset:* rst_ps]

# ---- the RISC-V SoC (RTL module reference)
set soc [create_bd_cell -type module -reference pynq_riscv_top rv_soc]

# ---- clocks and resets
connect_bd_net [get_bd_pins ps7/FCLK_CLK0] \
    [get_bd_pins ps7/M_AXI_GP0_ACLK] [get_bd_pins axi_ic/ACLK] [get_bd_pins axi_ic/S00_ACLK] \
    [get_bd_pins axi_ic/M00_ACLK] [get_bd_pins axi_ic/M01_ACLK] \
    [get_bd_pins axi_gpio_data/s_axi_aclk] [get_bd_pins axi_gpio_ctl/s_axi_aclk] \
    [get_bd_pins rst_ps/slowest_sync_clk] [get_bd_pins rv_soc/ps_clk]
connect_bd_net [get_bd_pins ps7/FCLK_RESET0_N] [get_bd_pins rst_ps/ext_reset_in]
connect_bd_net [get_bd_pins rst_ps/peripheral_aresetn] \
    [get_bd_pins axi_ic/ARESETN] [get_bd_pins axi_ic/S00_ARESETN] \
    [get_bd_pins axi_ic/M00_ARESETN] [get_bd_pins axi_ic/M01_ARESETN] \
    [get_bd_pins axi_gpio_data/s_axi_aresetn] [get_bd_pins axi_gpio_ctl/s_axi_aresetn]

# ---- AXI
connect_bd_intf_net [get_bd_intf_pins ps7/M_AXI_GP0]     [get_bd_intf_pins axi_ic/S00_AXI]
connect_bd_intf_net [get_bd_intf_pins axi_ic/M00_AXI]    [get_bd_intf_pins axi_gpio_data/S_AXI]
connect_bd_intf_net [get_bd_intf_pins axi_ic/M01_AXI]    [get_bd_intf_pins axi_gpio_ctl/S_AXI]

# ---- loader mailbox -> SoC
connect_bd_net [get_bd_pins axi_gpio_data/gpio_io_o] [get_bd_pins rv_soc/ps_data]
connect_bd_net [get_bd_pins axi_gpio_ctl/gpio_io_o]  [get_bd_pins rv_soc/ps_ctl]
connect_bd_net [get_bd_pins rv_soc/ps_status]        [get_bd_pins axi_gpio_ctl/gpio2_io_i]

# ---- board pins
create_bd_port -dir I -type clk -freq_hz 125000000 sysclk
create_bd_port -dir I -from 3 -to 0 btn
create_bd_port -dir O -from 3 -to 0 led
create_bd_port -dir O hdmi_tx_clk_p
create_bd_port -dir O hdmi_tx_clk_n
create_bd_port -dir O -from 2 -to 0 hdmi_tx_data_p
create_bd_port -dir O -from 2 -to 0 hdmi_tx_data_n
connect_bd_net [get_bd_ports sysclk]          [get_bd_pins rv_soc/sysclk]
connect_bd_net [get_bd_ports btn]             [get_bd_pins rv_soc/btn]
connect_bd_net [get_bd_ports led]             [get_bd_pins rv_soc/led]
connect_bd_net [get_bd_ports hdmi_tx_clk_p]   [get_bd_pins rv_soc/hdmi_tx_clk_p]
connect_bd_net [get_bd_ports hdmi_tx_clk_n]   [get_bd_pins rv_soc/hdmi_tx_clk_n]
connect_bd_net [get_bd_ports hdmi_tx_data_p]  [get_bd_pins rv_soc/hdmi_tx_data_p]
connect_bd_net [get_bd_ports hdmi_tx_data_n]  [get_bd_pins rv_soc/hdmi_tx_data_n]

assign_bd_address
validate_bd_design
save_bd_design

# ---- wrapper, synthesis, implementation, bitstream
set wrapper [make_wrapper -files [get_files rv_bd.bd] -top]
add_files -norecurse $wrapper
update_compile_order -fileset sources_1
set_property top rv_bd_wrapper [current_fileset]
generate_target all [get_files rv_bd.bd]

launch_runs impl_1 -to_step write_bitstream -jobs 4
wait_on_run impl_1
if {[get_property PROGRESS [get_runs impl_1]] != "100%"} { error "implementation did not finish - see build/rv_soc/rv_soc.runs/impl_1/runme.log" }

open_run impl_1
report_timing_summary -file $root/out/timing_summary.rpt
report_utilization    -file $root/out/utilization.rpt
file copy -force $root/build/rv_soc/rv_soc.runs/impl_1/rv_bd_wrapper.bit $root/out/rv_soc.bit
set hwh [exec find $root/build/rv_soc -name rv_bd.hwh]
file copy -force [lindex [split $hwh "\n"] 0] $root/out/rv_soc.hwh
puts "DONE: out/rv_soc.bit and out/rv_soc.hwh   (check out/timing_summary.rpt: WNS must be >= 0)"
