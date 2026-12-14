import os
# 1 MB (8,388,608 bits): 262144 words x 32 bits.
# A single OpenRAM bank hits a hard architectural word-count limit
# (sram_config.py: "Number of words exceeds 2048") well before this size,
# so this must be split across multiple banks - num_banks must be a power
# of 2. 256 banks -> 1024 words/bank, safely inside the range already
# proven to work in our smaller single-bank runs.
word_size = 32
num_words = 262144
num_banks = 256
num_rw_ports = 1
num_r_ports = 1
num_w_ports = 0
tech_name = "freepdk45"
nominal_corner_only = True
process_corners = ["TT"]
supply_voltages = [1.0]
temperatures = [25]
route_supplies = True
check_lvsdrc = False
output_name = "sram_1rw1r_262144_32_freepdk45"
output_path = os.path.join(os.path.dirname(os.path.abspath(__file__)), "macro_1mb")
verbose_level = 1
use_conda = False
