/* Check the six disputed equalities with the two original pairs of C routines. */
#include <math.h>
#include <stdio.h>

#define main upstream_main
#include "upstream/gr_hyperbolic_maxwell_2d_dg_p2.c"
#undef main

static int check(const char *label, double volume, double flux, double expected) {
    printf("%-5s  % .12g  % .12g\n", label, volume, 4 * flux);
    return !(fabs(volume - expected) < 1e-12 && fabs(4 * flux + expected) < 1e-12);
}

int main(void) {
    const gr_hyperbolic_maxwell_2d_coordinates xy = {0};
    const gr_hyperbolic_maxwell_2d_parameters p = {.c=1, .chi=0.5, .gamma=0.5};
    const gr_hyperbolic_maxwell_2d_state states[] = {
        {.Dz=1, .alpha=1, .beta_x=0.5},
        {.By=1, .alpha=1, .beta_x=0.5},
        {.Bz=1, .alpha=1, .beta_y=0.5}
    };
    int failures = 0;
    puts("term   volume  4*flux");
    for (size_t i = 0; i < sizeof states / sizeof states[0]; ++i) {
        const gr_hyperbolic_maxwell_2d_state u = states[i];
        if (!gr_hyperbolic_maxwell_2d_parameters_valid(&p) ||
            !gr_hyperbolic_maxwell_2d_state_valid(&u)) {
            fputs("The upstream validators rejected the input.\n", stderr);
            return 1;
        }
        /* Only mode zero is populated, exactly as in the two theorems. */
        const gr_hyperbolic_maxwell_2d_p2_modal_dg_state modes = {
            .dg_state_Dz_0=u.Dz, .dg_state_By_0=u.By, .dg_state_Bz_0=u.Bz,
            .dg_state_alpha_0=u.alpha, .dg_state_beta_x_0=u.beta_x,
            .dg_state_beta_y_0=u.beta_y
        };
        gr_hyperbolic_maxwell_2d_flux fx, fy;
        gr_hyperbolic_maxwell_2d_p2_modal_dg_volume_integral vx, vy;
        gr_hyperbolic_maxwell_2d_x_flux(&xy, &p, &u, &fx);
        gr_hyperbolic_maxwell_2d_y_flux(&xy, &p, &u, &fy);
        gr_hyperbolic_maxwell_2d_p2_modal_dg_x_volume_integral(&xy, &p, &modes, &vx);
        gr_hyperbolic_maxwell_2d_p2_modal_dg_y_volume_integral(&xy, &p, &modes, &vy);
        switch (i) {
        case 0:
            failures += check("x Dz", vx.dg_volume_integral_Dz_1, fx.flux_Dz, 2);
            failures += check("y psi", vy.dg_volume_integral_psi_3, fy.flux_psi, -1);
            break;
        case 1:
            failures += check("x By", vx.dg_volume_integral_By_1, fx.flux_By, 2);
            failures += check("y Bx", vy.dg_volume_integral_Bx_3, fy.flux_Bx, -2);
            break;
        case 2:
            failures += check("x phi", vx.dg_volume_integral_phi_1, fx.flux_phi, -1);
            failures += check("y Bz", vy.dg_volume_integral_Bz_3, fy.flux_Bz, 2);
            break;
        }
    }
    return failures != 0;
}
