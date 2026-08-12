create_clock -period 6.313 -name CLK [get_ports CLK]

set_false_path -from [get_ports PULSE]

set_output_delay  -clock CLK  -max  4.000 [get_ports CO[*]]
set_output_delay  -clock CLK  -min -0.500 [get_ports CO[*]]

# set_input_delay -clock CLK -max 5.900 [get_ports RST]
# set_input_delay -clock CLK -min 0.360 [get_ports RST]

# set_input_delay -clock CLK -max 5.900 [get_ports PULSE]
# set_input_delay -clock CLK -min 0.360 [get_ports PULSE]

# create_pblock Carry4Matrix
# add_cells_to_pblock [get_pblocks Carry4Matrix] [get_cells -quiet [list TDC/Carry4Chain_inst/GENERATE_CARRY4[0].CARRY4_inst]]

# set_property LOC SLICE_X0Y2:SLICE_X12Y149 [get_cells  TDC/Carry4Chain_inst/GENERATE_CARRY4[0].CARRY4_inst]
# add_cells_to_pblock [get_pblocks Pblock_CarryMatrix] [get_cells TDC/Carry4Chain_inst/GENERATE_CARRY4[0].CARRY4_inst]

# create_pblock pblock_1
# resize_pblock [get_pblocks pblock_1] -add {SLICE_X12Y125:SLICE_X21Y149}
