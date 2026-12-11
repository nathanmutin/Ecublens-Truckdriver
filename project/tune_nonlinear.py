"""Todo 4.3: tuning of the nonlinear filter.

For each tuning (Q, R, angle_lim) we report:
  - the largest phi in the terminal set Xf (Xf is cut at |phi| <= angle_lim),
  - the invariance violation of Xf in both directions (spec: <= 1e-7),
and, for each horizon N, the accepted hitch angle (bisection on phi, as in Todo 2.5).

Specs: accepted angle >= 33 deg, Xf passes invariance_violation in both directions,
no crash in tsf_benchmark (checked separately with `tsf_benchmark --filters nonlinear`).
"""

import numpy as np
import matplotlib.pyplot as plt

import tsf.filters as filters
from tsf.filters import NonlinearFilter, Tuning, invariance_violation
from tsf.model import Truck, jackknife_angle
from tsf.sets import lp_max

p = Truck()
WIDTH, DS = 12.0, 0.25

# Xf only depends on (Q, R, angle_lim), not on N: compute it once per tuning instead of
# once per filter. NonlinearFilter looks up `nonlinear_setup` in tsf.filters at call time.
_setup = filters.nonlinear_setup
_cache = {}


def cached_setup(p, width, d, ds, margin=0.1, tuning=None):
    key = (d, tuning.Q.tobytes(), tuning.R.tobytes(), tuning.angle_lim)
    if key not in _cache:
        _cache[key] = _setup(p, width, d, ds, margin, tuning)
    return _cache[key]


filters.nonlinear_setup = cached_setup


def accepted_angle(flt, lo=0.0, hi=60.0, tol=0.05):
    """Largest phi (deg) such that the filter finds a plan from (0, 0, 0, phi) with u_D = 0."""
    while hi - lo > tol:
        mid = (lo + hi) / 2
        flt.reset()  # start IPOPT from the LQR guess, not from the previous plan
        if flt.solve(np.array([0, 0, 0, np.deg2rad(mid)]), 0.0).ok:
            lo = mid
        else:
            hi = mid
    return lo


horizons = [10, 20, 30, 40, 60, 80]
angle_lims = [10, 15, 20, 25]  # deg
weights = {
    "Q = I": np.eye(3),
    "Q = diag(1,100,100)": np.diag([1, 100, 100]),
}
R = np.eye(1)

fig, axes = plt.subplots(1, len(weights), figsize=(6 * len(weights), 4.5), sharey=True)

for ax, (label, Q) in zip(np.atleast_1d(axes), weights.items()):
    for lim in angle_lims:
        tuning = Tuning(horizons[0], Q, R, np.deg2rad(lim))

        # Terminal set: size along phi and invariance check, in both directions
        try:
            sets = {d: cached_setup(p, WIDTH, d, DS, tuning=tuning) for d in (1, -1)}
        except (ValueError, RuntimeError) as e:
            print(f"{label}, angle_lim={lim}: no terminal set ({e})")
            continue
        phi_max = np.rad2deg(lp_max(np.array([0, 0, 1.0]), sets[-1].Xf.A, sets[-1].Xf.b))
        viol = {d: invariance_violation(s.Xf, s.K, p, d, DS, WIDTH) for d, s in sets.items()}
        ok = all(v <= 1e-7 for v in viol.values())
        print(f"\n{label}, angle_lim={lim} deg: Xf phi max = {phi_max:.2f} deg, "
              f"violation fwd = {viol[1]:.2e}, rev = {viol[-1]:.2e} ({'pass' if ok else 'FAIL'})")

        angles = []
        for N in horizons:
            tuning.N = N
            flt = NonlinearFilter(p, WIDTH, -1, DS, tuning=tuning)
            angles.append(accepted_angle(flt))
            print(f"  N={N:3d}: accepted hitch angle {angles[-1]:.2f} deg")

        ax.plot(horizons, angles, "o-", label=f"angle_lim = {lim}°")

    ax.axhline(33, color="red", ls="--", label="spec (33°)")
    ax.axhline(np.rad2deg(jackknife_angle(p)), color="gray", ls=":", label="jackknife angle")
    ax.axhline(55, color="black", ls="-.", label="hitch bound (55°)")
    ax.set_title(f"{label}, R = 1")
    ax.set_xlabel("Prediction horizon N")
    ax.grid()
    ax.legend()

np.atleast_1d(axes)[0].set_ylabel("Accepted hitch angle (deg)")
fig.tight_layout()
fig.savefig("tuning fig/nonlinear_accepted_angle.pdf")
plt.show()
