import numpy as np
import matplotlib.pyplot as plt
from matplotlib.patches import Patch
from pathlib import Path
from tsf.model import Truck
from tsf.filters import linear_setup, Tuning

p = Truck()

weights = [
    ("Q = I", np.eye(3)),
    ("Q = diag(1,100,100)", np.diag([1, 100, 100]))
]

fig, axes = plt.subplots(2, 2, figsize=(10, 8))

for i, (label, Q) in enumerate(weights):
    tuning = Tuning(30, Q, np.eye(1))
    lin = linear_setup(p, 12.0, -1, 0.25, tuning=tuning)

    for j, dims in enumerate([(1, 2), (0, 2)]):
        ax = axes[i, j]

        lin.X.projection(dims=dims).plot(ax, color="lightgray")
        lin.Xf.projection(dims=dims).plot(ax, color="royalblue")

        ax.set_title(label)
        ax.set_xlabel(r"$\theta$ (rad)" if j == 0 else r"$p_y$ (m)")
        ax.set_ylabel(r"$\phi$ (rad)")
        ax.grid(alpha=0.3)

        ax.legend(handles=[
            Patch(facecolor="lightgray", label=r"$X$"),
            Patch(facecolor="royalblue", label=r"$X_f$")
        ])

plt.tight_layout()

output = Path(__file__).parent / "plots"
output.mkdir(exist_ok=True)

plt.savefig(output / "linear_terminal_sets.pdf",
            bbox_inches="tight")

plt.show()