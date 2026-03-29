import dynamic_module as dm

def build_sim(phi=0.582):
    p = dm.DynamicParams()
    p.kMax = 40
    p.deltaK = 0.2
    p.phi = phi
    p.deltaT = 1e-7
    p.mu = 2.0
    p.alfa = 1.305
    p.d = 1.0
    p.short_Time = 10
    p.mid_Time = 1000
    p.decimaciones = 30
    return dm.DynamicModule(p)

sim = build_sim()
sim.short_time()
sim.mid_time(10, 1010)
sim.long_time()