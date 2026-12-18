import os
import shutil
import sys
import numpy as np
from common import OUT, PROJECT, log_to
from tsf.model import Truck, jackknife_angle
from tsf.scripts.model_experiments import main

p = Truck()
log_to("1.2_jackknife.txt")

print(f"jackknife_angle: {np.rad2deg(jackknife_angle(p)):.8f} deg\n")

# Hitch angle at full lock in simulation (tsf_model_experiments equilibria)
os.chdir(PROJECT)
sys.argv = ["tsf_model_experiments", "equilibria"]
main()
shutil.copy("plots/model_equilibria.pdf", OUT / "1.2_equilibria.pdf")
