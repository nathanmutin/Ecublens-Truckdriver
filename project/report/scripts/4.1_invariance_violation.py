from common import log_to
from tsf.model import Truck
from tsf.filters import linear_setup, nonlinear_setup, invariance_violation

p = Truck()
log_to("4.1_invariance_violation.txt")

# Terminal set of Part 2
for d, name in [(-1, "reverse"), (1, "forward")]:
    lin = linear_setup(p, 12.0, d, 0.25)
    v = invariance_violation(lin.Xf, lin.K, p, d, 0.25, 12.0)
    print(f"Linear filter (Part 2), {name}: {v:.2e}")

# Terminal set of the nonlinear filter
for d, name in [(-1, "reverse"), (1, "forward")]:
    nl = nonlinear_setup(p, 12.0, d, 0.25)
    v = invariance_violation(nl.Xf, nl.K, p, d, 0.25, 12.0)
    print(f"Nonlinear filter, {name}: {v:.2e}")

print("A set passes when the violation is <= 1e-7")
