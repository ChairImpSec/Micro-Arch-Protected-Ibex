import os
# 32768 bits (1024 words x 32 bits), 1rw - single bank
word_size = 32
num_words = 1024
num_rw_ports = 1
num_r_ports = 0
num_w_ports = 0
tech_name = "freepdk45"
nominal_corner_only = True
process_corners = ["TT"]
supply_voltages = [1.0]
temperatures = [25]
route_supplies = True
check_lvsdrc = False
output_name = "sram_1rw_1024_32_freepdk45"
output_path = os.path.join(os.path.dirname(os.path.abspath(__file__)), "macro_1rw_1024")
verbose_level = 1
use_conda = False
