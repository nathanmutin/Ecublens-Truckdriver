from tsf.model import Truck, Trailer
from tsf.filters import default_tuning, nonlinear_setup, invariance_violation
p = Truck(trailers=(Trailer(), Trailer()))
print(default_tuning('nonlinear', p))
for d in (1, -1):
    setup = nonlinear_setup(p, 12., d, .25)
    print(d, invariance_violation(setup.Xf, setup.K, p, d, .25, 12.))
