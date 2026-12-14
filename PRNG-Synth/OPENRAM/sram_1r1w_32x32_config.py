import os
# Closest OpenRAM/FreePDK45-bitcell-supported approximation of the
# FF_Memory/CoCo_SecureMemory port structure (1 write + 2 independent
# reads = 3 ports) - the bundled FreePDK45 bitcell only supports up to 2
# total ports, so this uses 1 read/write port + 1 read-only port instead.
word_size = 32
num_words = 32

num_rw_ports = 1
num_r_ports = 1
num_w_ports = 0

tech_name = "freepdk45"
nominal_corner_only = True
process_corners = ["TT"]
supply_voltages = [1.0]
temperatures = [25]

route_supplies = True
check_lvsdrc = True

output_name = "sram_1rw1r_32_32_freepdk45"
output_path = os.path.join(os.path.dirname(os.path.abspath(__file__)), "macro")

verbose_level = 2
use_conda = False
