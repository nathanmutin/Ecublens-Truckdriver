import numpy as np
from common import log_to
from tsf.model import Truck
from tsf.filters import TubeFilter, Tuning
from tsf.sets import lp_max

p = Truck()
log_to("3.1_tuning.txt")


def measure(tuning):
    try:
        f = TubeFilter(p, 12.0, -1, tuning=tuning)
    except ValueError:
        print("Empty tightened constraints")
        return

    tube = f.tube
    ratio = tube.u_tilde / p.u_max
    phi_bound = np.rad2deg(lp_max(np.array([0, 0, 1]), tube.X_tilde.A, tube.X_tilde.b))

    # Accepted hitch angle by bisection
    lo, hi = 0.0, 60.0

    while hi - lo > 0.01:
        mid = (lo + hi) / 2
        f.reset()
        plan = f.solve(np.array([0, 0, 0, np.deg2rad(mid)]), 0)

        if plan.ok:
            lo = mid
        else:
            hi = mid

    print(f"Steering capacity: {100 * ratio:.2f}%")
    print(f"Tightened hitch bound: {phi_bound:.2f} deg")
    print(f"Accepted hitch angle: {lo:.2f} deg")


# First table: angle_lim, with Q = I
for lim in [15, 20, 22, 25]:
    print(f"\nQ = I, angle_lim = {lim} deg")
    measure(Tuning(40, np.eye(3), np.eye(1), np.deg2rad(lim)))

# Second table: weight on p_y, with angle_lim = 20 deg
for q in [1, 0.1, 0.01, 0.001]:
    print(f"\nQ = diag({q}, 1, 1), angle_lim = 20 deg")
    measure(Tuning(40, np.diag([q, 1, 1]), np.eye(1), np.deg2rad(20)))
