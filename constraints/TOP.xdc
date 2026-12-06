## This file is a general .xdc for the Basys3 rev B board
## To use it in a project: Lector temperatura TMP121 through SPI

# Clock signal
set_property PACKAGE_PIN W5 [get_ports CLK]							
	set_property IOSTANDARD LVCMOS33 [get_ports CLK]
	create_clock -add -name sys_clk_pin -period 10.00 -waveform {0 5} [get_ports CLK]
 
# LEDs
set_property PACKAGE_PIN U16 [get_ports {LED[0]}]					
	set_property IOSTANDARD LVCMOS33 [get_ports {LED[0]}]
set_property PACKAGE_PIN E19 [get_ports {LED[1]}]					
	set_property IOSTANDARD LVCMOS33 [get_ports {LED[1]}]
set_property PACKAGE_PIN U19 [get_ports {LED[2]}]					
	set_property IOSTANDARD LVCMOS33 [get_ports {LED[2]}]
set_property PACKAGE_PIN V19 [get_ports {LED[3]}]					
	set_property IOSTANDARD LVCMOS33 [get_ports {LED[3]}]
set_property PACKAGE_PIN W18 [get_ports {LED[4]}]					
	set_property IOSTANDARD LVCMOS33 [get_ports {LED[4]}]
set_property PACKAGE_PIN U15 [get_ports {LED[5]}]					
	set_property IOSTANDARD LVCMOS33 [get_ports {LED[5]}]
set_property PACKAGE_PIN U14 [get_ports {LED[6]}]					
	set_property IOSTANDARD LVCMOS33 [get_ports {LED[6]}]
set_property PACKAGE_PIN V14 [get_ports {LED[7]}]					
	set_property IOSTANDARD LVCMOS33 [get_ports {LED[7]}]
set_property PACKAGE_PIN V13 [get_ports {LED[8]}]					
	set_property IOSTANDARD LVCMOS33 [get_ports {LED[8]}]
set_property PACKAGE_PIN V3 [get_ports {LED[9]}]					
	set_property IOSTANDARD LVCMOS33 [get_ports {LED[9]}]
set_property PACKAGE_PIN W3 [get_ports {LED[10]}]					
	set_property IOSTANDARD LVCMOS33 [get_ports {LED[10]}]
set_property PACKAGE_PIN U3 [get_ports {LED[11]}]					
	set_property IOSTANDARD LVCMOS33 [get_ports {LED[11]}]
set_property PACKAGE_PIN P3 [get_ports {LED[12]}]					
	set_property IOSTANDARD LVCMOS33 [get_ports {LED[12]}]
set_property PACKAGE_PIN N3 [get_ports {LED[13]}]					
	set_property IOSTANDARD LVCMOS33 [get_ports {LED[13]}]
set_property PACKAGE_PIN P1 [get_ports {LED[14]}]					
	set_property IOSTANDARD LVCMOS33 [get_ports {LED[14]}]
set_property PACKAGE_PIN L1 [get_ports {LED[15]}]					
	set_property IOSTANDARD LVCMOS33 [get_ports {LED[15]}]
	
	
#7 segment display
set_property PACKAGE_PIN W7 [get_ports {SSEG[7]}]					
	set_property IOSTANDARD LVCMOS33 [get_ports {SSEG[7]}]
set_property PACKAGE_PIN W6 [get_ports {SSEG[6]}]					
	set_property IOSTANDARD LVCMOS33 [get_ports {SSEG[6]}]
set_property PACKAGE_PIN U8 [get_ports {SSEG[5]}]					
	set_property IOSTANDARD LVCMOS33 [get_ports {SSEG[5]}]
set_property PACKAGE_PIN V8 [get_ports {SSEG[4]}]					
	set_property IOSTANDARD LVCMOS33 [get_ports {SSEG[4]}]
set_property PACKAGE_PIN U5 [get_ports {SSEG[3]}]					
	set_property IOSTANDARD LVCMOS33 [get_ports {SSEG[3]}]
set_property PACKAGE_PIN V5 [get_ports {SSEG[2]}]					
	set_property IOSTANDARD LVCMOS33 [get_ports {SSEG[2]}]
set_property PACKAGE_PIN U7 [get_ports {SSEG[1]}]					
	set_property IOSTANDARD LVCMOS33 [get_ports {SSEG[1]}]
set_property PACKAGE_PIN V7 [get_ports {SSEG[0]}]						
	set_property IOSTANDARD LVCMOS33 [get_ports {SSEG[0]}]

set_property PACKAGE_PIN U2 [get_ports {XIF[0]}]					
	set_property IOSTANDARD LVCMOS33 [get_ports {XIF[0]}]
set_property PACKAGE_PIN U4 [get_ports {XIF[1]}]					
	set_property IOSTANDARD LVCMOS33 [get_ports {XIF[1]}]
set_property PACKAGE_PIN V4 [get_ports {XIF[2]}]					
	set_property IOSTANDARD LVCMOS33 [get_ports {XIF[2]}]
set_property PACKAGE_PIN W4 [get_ports {XIF[3]}]					
	set_property IOSTANDARD LVCMOS33 [get_ports {XIF[3]}]


#Buttons
set_property PACKAGE_PIN U18 [get_ports RST]						
	set_property IOSTANDARD LVCMOS33 [get_ports RST]
 
#Pmod Header JB
#Sch name = JB1
set_property PACKAGE_PIN A14 [get_ports SPI_CLK]					
	set_property IOSTANDARD LVCMOS33 [get_ports SPI_CLK]
#Sch name = JB2
set_property PACKAGE_PIN A16 [get_ports SPI_CS]					
	set_property IOSTANDARD LVCMOS33 [get_ports SPI_CS]
#Sch name = JB3
    set_property PACKAGE_PIN B15 [get_ports SPI_MISO_TEST]                    
        set_property IOSTANDARD LVCMOS33 [get_ports SPI_MISO_TEST]
	

#Pmod Header JC
#Sch name = JC1
set_property PACKAGE_PIN K17 [get_ports SPI_MISO]					
	set_property IOSTANDARD LVCMOS33 [get_ports SPI_MISO]

## Switches for checking modes and variants
## mode_out: 0: Mode Sortida lectura temp SPI HEXA; 1: Mode sortida temp en decimal
set_property PACKAGE_PIN V17 [get_ports MODE]					
	set_property IOSTANDARD LVCMOS33 [get_ports MODE]