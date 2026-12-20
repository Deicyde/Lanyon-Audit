/* Compile once per dimension. Only the upstream example's main is renamed. */
#include <stdio.h>
#define main upstream_main
#if DIM == 2
#include "gr_maxwell_2d.c"
#define GR(name) gr_maxwell_2d_##name
#elif DIM == 3
#include "gr_maxwell_3d.c"
#define GR(name) gr_maxwell_3d_##name
#else
#error "Use -DDIM=2 or -DDIM=3"
#endif
#undef main

int main(void) {
    const GR(coordinates) origin = {0};
    const GR(parameters) p = {.c = 1};
    const GR(state) u0 = {.alpha = 1}, u1 = {.alpha = 1, .Dz = 1},
                    u2 = {.alpha = 1, .Dz = 0.5}, rhs = {.Dz = 1};
    const double dt = 1;
    const double expected = 0.75 * u0.Dy + 0.25 * (u1.Dy + dt * rhs.Dy);
    if (!GR(parameters_valid)(&p) || !GR(state_valid)(&u0) ||
        !GR(state_valid)(&u1) || !GR(state_valid)(&u2)) {
        fprintf(stderr, "Upstream input validation failed\n");
        return 1;
    }

#define PROBE(direction) do {                                                \
    GR(ssp_rk3_stage_family) out = {0};                                      \
    create_stages().direction##_stage_family(&origin, &origin, &origin,       \
        &u0, &u1, &u2, &rhs, &rhs, &rhs, &p, dt, &out);                     \
    printf("C %dD %-6s stage 2 Dy = %g, expected %g\n",                     \
           DIM, #direction, out.stage2.stage_Dy, expected);                  \
    if (out.stage2.stage_Dy != 0.25 || expected != 0.0) return 1;            \
} while (0)

    PROBE(x);
    PROBE(y);
#if DIM == 3
    PROBE(z);
#endif
    PROBE(source);
    return 0;
}
