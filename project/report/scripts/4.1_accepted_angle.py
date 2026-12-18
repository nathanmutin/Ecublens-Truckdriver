import numpy as np
import matplotlib.pyplot as plt
from common import OUT, log_to
from tsf.model import Truck, jackknife_angle
from tsf.filters import NonlinearFilter, Tuning
from tsf.sets import lp_max

p = Truck()
log_to("4.1_accepted_angle.txt")



def accepted_angle(flt: NonlinearFilter):
    low = 0.0
    high = 60.0

    while high - low > 0.05:
        mid = (low + high) / 2

        flt.reset()
        # Set the initial hitch angle to mid degrees and solve the filter plan
        plan = flt.solve(np.array([0, 0, 0, np.deg2rad(mid)]), 0.0)
        
        if plan.ok:
            low = mid
        else:
            high = mid

    return low


horizons = [10, 20, 30, 40, 60, 80]
angle_lims = [10, 15, 20, 25, 30]

weights = {
    "Q = I": np.eye(3),
    "Q = diag(1,100,100)": np.diag([1, 100, 100])
}

fig, axes = plt.subplots(1, 2, figsize=(12, 4.5), sharey=True)

for ax, (label, Q) in zip(axes, weights.items()):
    for lim in angle_lims:
        angles = []

        for N in horizons:
            tuning = Tuning(N, Q, np.eye(1), np.deg2rad(lim))

            try:
                flt = NonlinearFilter(p, 12.0, -1, tuning=tuning)
            except ValueError:
                print(f"{label}, angle_lim = {lim} deg: no terminal set")
                break

            if N == horizons[0]:
                Xf = flt.terminal.Xf
                phi_max = np.rad2deg(lp_max(np.array([0, 0, 1]), Xf.A, Xf.b))
                print(f"\n{label}, angle_lim = {lim} deg: largest phi in Xf = {phi_max:.2f} deg")

            angle = accepted_angle(flt)
            angles.append(angle)

            print(f"  N = {N}: {angle:.2f} deg")

        if angles:
            ax.plot(horizons, angles, "o-", label=f"angle_lim = {lim}°")

    ax.axhline(33, color="red", linestyle="--", label="spec (33°)")
    ax.axhline(np.rad2deg(jackknife_angle(p)), color="gray", linestyle=":", label="jackknife angle")
    ax.axhline(55, color="black", linestyle="-.", label="hitch bound (55°)")
    ax.set_title(f"{label}, R = 1")
    ax.set_xlabel("Prediction horizon N")
    ax.grid()
    ax.legend(loc="upper left")

axes[0].set_ylabel("Accepted hitch angle (deg)")
plt.tight_layout()
plt.savefig(OUT / "4.1_accepted_angle.pdf")
plt.show()
