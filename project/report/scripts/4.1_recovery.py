import numpy as np
from common import log_to
from tsf.model import Truck, advance, corners
from tsf.filters import NonlinearFilter

p = Truck()
log_to("4.1_recovery.txt")

# Plan of our tuning just below its accepted angle (36.65 deg, see 4.1_accepted_angle)
flt = NonlinearFilter(p, 12.0, -1)
flt.reset()
plan = flt.solve(np.array([0, 0, 0, np.deg2rad(36.55)]), 0.0)
full_lock = np.mean(np.abs(plan.u) > 0.999 * p.u_max)
print(f"Plan from 36.55 deg: {100 * full_lock:.0f}% of the steps at full lock\n")

# Full counter-lock from (0, 0, phi_0) until phi = 0, in reverse
print("phi_0 (deg) | distance (m) | theta (deg) | p_y (m) | max corner (m)")

for phi0 in [30, 34, 36, 38, 40]:
    x = np.array([0, 0, 0, np.deg2rad(phi0)])
    s = 0.0
    corner_max = 0.0

    while x[3] > 0:
        x = advance(x, p.u_max, -1, 0.25, p)
        s += 0.25
        corner_max = max(corner_max, np.abs(corners(x, p)[:, 1]).max())

    print(f"{phi0} | {s:.2f} | {np.rad2deg(x[2]):.1f} | {x[1]:.2f} | {corner_max:.2f}")

print("Corner limit: 12 / 2 - 0.1 = 5.90 m")
