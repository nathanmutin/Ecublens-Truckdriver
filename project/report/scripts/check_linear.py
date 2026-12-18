import numpy as np
import matplotlib.pyplot as plt
from dataclasses import replace
from common import OUT
from tsf.model import Truck, linear_corners
from tsf.filters import LinearFilter, default_tuning

p = Truck()
tuning = replace(default_tuning("linear", p), N=40)
flt = LinearFilter(p, 12.0, -1, tuning=tuning)

A, B = flt.lin.A, flt.lin.B
C, c0 = linear_corners(p)

states = [
    np.array([0, 0, 0, np.deg2rad(20)]),
    np.array([0, 3, 0, 0])
]

fig, axes = plt.subplots(4, 3, figsize=(15, 10))

for i, xfull in enumerate(states):
    for j, u_D in enumerate([0, p.u_max, -p.u_max]):
        plan = flt.solve(xfull, u_D)

        if not plan.ok:
            continue

        xs = [xfull[1:]]

        for u in plan.u:
            xs.append(A @ xs[-1] + B[:, 0] * u)

        xs = np.array(xs)
        ys = xs @ C.T + c0
        s = np.arange(len(xs)) * flt.ds

        ax = axes[2*i, j]
        ax.plot(s, np.rad2deg(xs[:, 1]), label="theta")
        ax.plot(s, np.rad2deg(xs[:, 2]), label="phi")
        ax.axhline(30, color="red", linestyle="--")
        ax.axhline(-30, color="red", linestyle="--")
        ax.set_title(f"State {i+1}, u_D = {u_D:.3f}")
        ax.set_ylabel("Angle (deg)")
        ax.legend()

        ax = axes[2*i+1, j]
        ax.plot(s, ys)
        ax.axhline(5.9, color="red", linestyle="--")
        ax.axhline(-5.9, color="red", linestyle="--")
        ax.set_ylabel("Corner position (m)")
        ax.set_xlabel("Distance (m)")

plt.tight_layout()
plt.savefig(OUT / "linear_plan_check.png")
plt.show()
