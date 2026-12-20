/* Compile with the unmodified upstream implementation in the include path. */
#include <stdio.h>
#define main upstream_main
#include "gr_hyperbolic_maxwell_1d.c"
#undef main

int main(void) {
    const gr_hyperbolic_maxwell_1d_coordinates c = {0};
    const gr_hyperbolic_maxwell_1d_parameters p = {.c = 1, .chi = 1, .gamma = 1};
    const gr_hyperbolic_maxwell_1d_state u = {.alpha = 0.25};
    const gr_hyperbolic_maxwell_1d_state w = {.Dx = 2, .phi = 1, .alpha = 0.25};
    if (!gr_hyperbolic_maxwell_1d_state_valid(&u) ||
        !gr_hyperbolic_maxwell_1d_state_valid(&w) ||
        !gr_hyperbolic_maxwell_1d_parameters_valid(&p)) return 1;

    gr_hyperbolic_maxwell_1d_flux f = {0}, g = {0};
    gr_hyperbolic_maxwell_1d_x_flux(&c, &p, &u, &f);
    gr_hyperbolic_maxwell_1d_x_flux(&c, &p, &w, &g);
    if (g.flux_Dx - f.flux_Dx != 1 || g.flux_phi - f.flux_phi != 0.5 ||
        g.flux_Dy != f.flux_Dy || g.flux_Dz != f.flux_Dz ||
        g.flux_Bx != f.flux_Bx || g.flux_By != f.flux_By || g.flux_Bz != f.flux_Bz ||
        g.flux_psi != f.flux_psi || g.flux_alpha != f.flux_alpha ||
        g.flux_beta_x != f.flux_beta_x || g.flux_beta_y != f.flux_beta_y ||
        g.flux_beta_z != f.flux_beta_z) return 2;

    gr_hyperbolic_maxwell_1d_wavespeed a = {0};
    gr_hyperbolic_maxwell_1d_x_wavespeed(&c, &p, &u, &a);
    const double speeds[] = {a.mu1, a.mu2, a.mu3, a.mu4, a.mu5, a.mu6,
                             a.mu7, a.mu8, a.mu9, a.mu10, a.mu11, a.mu12};
    for (int i = 0; i < 12; ++i)
        if (fabs(speeds[i]) != (i < 8 ? 0.25 : 0)) return 3;

    gr_hyperbolic_maxwell_1d_hll_speed_family h = {0};
    gr_hyperbolic_maxwell_1d_hll_x_speed_family(&c, &c, &u, &w, &p, &h);
    if (h.speed1 != -0.25 || h.speed2 != 0.25) return 4;
    printf("C: valid inputs, flux jump (Dx, phi) = (%g, %g), max |mu| = %g, HLL speeds [%g, %g]\n",
           g.flux_Dx - f.flux_Dx, g.flux_phi - f.flux_phi, fabs(a.mu1), h.speed1, h.speed2);
    return 0;
}
