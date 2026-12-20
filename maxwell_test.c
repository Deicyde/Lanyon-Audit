/* Evaluate the two sides of the disputed equality using Lanyon's C routines. */
#include <math.h>
#include <stdio.h>

#define main upstream_main
#include "upstream/gr_hyperbolic_maxwell_2d_dg_p2.c"
#undef main

int main(void) {
    const gr_hyperbolic_maxwell_2d_coordinates xy = {0};
    const gr_hyperbolic_maxwell_2d_parameters p = {.c=1, .chi=0.5, .gamma=0.5};
    const gr_hyperbolic_maxwell_2d_state u = {.Dz=1, .alpha=1, .beta_x=0.5};
    const gr_hyperbolic_maxwell_2d_p2_modal_dg_state modes = {
        .dg_state_Dz_0=1, .dg_state_alpha_0=1, .dg_state_beta_x_0=0.5
    };
    gr_hyperbolic_maxwell_2d_flux flux;
    gr_hyperbolic_maxwell_2d_p2_modal_dg_volume_integral vol;
    if (!gr_hyperbolic_maxwell_2d_parameters_valid(&p) ||
        !gr_hyperbolic_maxwell_2d_state_valid(&u)) {
        fputs("The upstream validators rejected the input.\n", stderr);
        return 1;
    }
    gr_hyperbolic_maxwell_2d_x_flux(&xy, &p, &u, &flux);
    gr_hyperbolic_maxwell_2d_p2_modal_dg_x_volume_integral(&xy, &p, &modes, &vol);
    double lhs = vol.dg_volume_integral_Dz_1;
    double rhs = 4 * flux.flux_Dz;
    printf("x flux for Dz = %.17g\n", flux.flux_Dz);
    printf("volume term = %.17g\n4 times the flux = %.17g\n", lhs, rhs);
    /* Success means that the reported discrepancy was reproduced. */
    return (fabs(lhs - 2) < 1e-12 && fabs(rhs + 2) < 1e-12) ? 0 : 1;
}
