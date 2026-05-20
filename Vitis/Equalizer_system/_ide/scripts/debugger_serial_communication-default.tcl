# Usage with Vitis IDE:
# In Vitis IDE create a Single Application Debug launch configuration,
# change the debug type to 'Attach to running target' and provide this 
# tcl script in 'Execute Script' option.
# Path of this script: Z:\EQ\EQ6\serial_comm\Equalizer_system\_ide\scripts\debugger_serial_communication-default.tcl
# 
# 
# Usage with xsct:
# To debug using xsct, launch xsct and run below command
# source Z:\EQ\EQ6\serial_comm\Equalizer_system\_ide\scripts\debugger_serial_communication-default.tcl
# 
connect -url tcp:127.0.0.1:3121
targets -set -nocase -filter {name =~ "*microblaze*#0" && bscan=="USER2" }
loadhw -hw Z:/EQ/EQ6/serial_comm/MicroBlaze_wrapper_1/export/MicroBlaze_wrapper_1/hw/MicroBlaze_wrapper3.xsa -regs
configparams mdm-detect-bscan-mask 2
targets -set -nocase -filter {name =~ "*microblaze*#0" && bscan=="USER2" }
rst -system
after 3000
targets -set -nocase -filter {name =~ "*microblaze*#0" && bscan=="USER2" }
dow Z:/EQ/EQ6/serial_comm/Equalizer/Debug/Equalizer.elf
targets -set -nocase -filter {name =~ "*microblaze*#0" && bscan=="USER2" }
con
