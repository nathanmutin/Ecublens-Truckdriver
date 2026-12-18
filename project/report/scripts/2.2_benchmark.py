import os
import sys
from common import PROJECT, log_to
from tsf.scripts.benchmark import main

log_to("2.2_benchmark.txt")

# tsf_benchmark --filters off linear, run from the project folder
os.chdir(PROJECT)
sys.argv = ["tsf_benchmark", "--filters", "off", "linear"]
main()
