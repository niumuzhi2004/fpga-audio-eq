# 
# Usage: To re-create this platform project launch xsct with below options.
# xsct Z:\EQ\EQ6\serial_comm\MicroBlaze_wrapper_1\platform.tcl
# 
# OR launch xsct and run below command.
# source Z:\EQ\EQ6\serial_comm\MicroBlaze_wrapper_1\platform.tcl
# 
# To create the platform in a different location, modify the -out option of "platform create" command.
# -out option specifies the output directory of the platform project.

platform create -name {MicroBlaze_wrapper_1}\
-hw {Z:\EQ\EQ6\EQ\MicroBlaze_wrapper.xsa}\
-out {Z:/EQ/EQ6/serial_comm}

platform write
domain create -name {standalone_microblaze_0} -display-name {standalone_microblaze_0} -os {standalone} -proc {microblaze_0} -runtime {cpp} -arch {32-bit} -support-app {hello_world}
platform generate -domains 
platform active {MicroBlaze_wrapper_1}
platform generate -quick
platform generate
platform active {MicroBlaze_wrapper_1}
platform config -updatehw {Z:/EQ/EQ6/EQ/MicroBlaze_wrapper.xsa}
platform active {MicroBlaze_wrapper_1}
platform config -updatehw {Z:/EQ/EQ6/EQ/MicroBlaze_wrapper.xsa}
platform config -updatehw {Z:/EQ/EQ6/EQ/MicroBlaze_wrapper1.xsa}
platform generate -domains 
platform clean
platform generate
platform config -updatehw {Z:/EQ/EQ6/EQ/MicroBlaze_wrapper2.xsa}
platform generate -domains 
platform active {MicroBlaze_wrapper_1}
platform config -updatehw {Z:/EQ/EQ6/EQ/MicroBlaze_wrapper3.xsa}
platform generate -domains 
