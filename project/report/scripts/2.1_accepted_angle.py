import numpy as np
import matplotlib.pyplot as plt
from common import OUT, log_to
from tsf.model import Truck
from tsf.filters import LinearFilter, Tuning

p = Truck()
log_to("2.1_accepted_angle.txt")


def accepted_angle(flt):
    low = 0.0
    high = 60.0

    while high - low > 0.01:
        mid = (low + high) / 2

        xfull = np.array([0, 0, 0, np.deg2rad(mid)])

        flt.reset()
        plan = flt.solve(xfull, 0.0)

        if plan.ok:
            low = mid
        else:
            high = mid

    return low


horizons = [5, 10, 15, 20, 30, 40, 60]

weights = {
    "Q = I": np.eye(3),
    "Q = diag(1,100,100)": np.diag([1, 100, 100])
}

for label, Q in weights.items():
    angles = []

    for N in horizons:
        tuning = Tuning(N, Q, np.eye(1))
        flt = LinearFilter(p, 12.0, -1, tuning=tuning)

        angle = accepted_angle(flt)
        angles.append(angle)

        print(f"{label}, N={N}: {angle:.2f} deg")

    plt.plot(horizons, angles, "o-", label=label)

plt.axhline(30, color="red", linestyle="--", label="Required angle")
plt.xlabel("Prediction horizon N")
plt.ylabel("Accepted hitch angle (deg)")
plt.legend()
plt.grid()
plt.tight_layout()
plt.savefig(OUT / "2.1_accepted_angle.pdf")
plt.show()
