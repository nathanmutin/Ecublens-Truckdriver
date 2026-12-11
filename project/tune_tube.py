import numpy as np
from dataclasses import replace
from tsf.model import Truck
from tsf.filters import TubeFilter, default_tuning
from tsf.sets import lp_max

p = Truck()
initial = default_tuning("tube", p)

def measure(tuning):
    try:
        f = TubeFilter(p, 12.0, -1, tuning=tuning)
    except ValueError:
        print("Empty tightened constraints")
        return

    tube = f.tube
    ratio = tube.u_tilde / p.u_max
    phi_bound = np.rad2deg(lp_max(np.array([0, 0, 1]),tube.X_tilde.A, tube.X_tilde.b))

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


for q in [1, 0.1, 0.01, 0.001]:
    print(f"\nQ = diag({q}, 1, 1)")
    measure(replace(
        initial,
        angle_lim=np.deg2rad(20),
        Q=np.diag([q, 1, 1])
    ))