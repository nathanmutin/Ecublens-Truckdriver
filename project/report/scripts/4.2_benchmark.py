import os
import shutil
import sys
from common import OUT, PROJECT, log_to
from tsf.scripts.benchmark import main

log_to("4.2_benchmark.txt")

# tsf_benchmark --filters linear tube nonlinear, run from the project folder
os.chdir(PROJECT)
sys.argv = ["tsf_benchmark", "--filters", "linear", "tube", "nonlinear"]
main()

for driver in ["constant", "weaving", "switching"]:
    shutil.copy(f"plots/benchmark_{driver}_states.pdf", OUT / f"4.2_benchmark_{driver}.pdf")
