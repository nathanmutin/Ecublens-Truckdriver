import os
import shutil
import sys
from common import OUT, PROJECT, log_to
from tsf.model import Truck
from tsf.scripts.model_experiments import main

p = Truck()
log_to("1.1_growth.txt")

# Rates of the linear model, phi(s) = phi_0 exp(-d s / L1)
L1 = p.trailers[0].L
print(f"Linear model: {-1 / L1:+.4f} 1/m forward, {1 / L1:+.4f} 1/m in reverse\n")

# Rates measured on the full model (tsf_model_experiments growth)
os.chdir(PROJECT)
sys.argv = ["tsf_model_experiments", "growth"]
main()
shutil.copy("plots/model_growth.pdf", OUT / "1.1_growth.pdf")
