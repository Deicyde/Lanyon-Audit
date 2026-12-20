/* Check whether either zero-gradient routine writes its last output field.
   Both output buffers are fully initialized before the calls. */
#include <stdio.h>
#define main upstream_main
#include "hyperbolic_maxwell_2d.c"
#undef main

int main(void) {
    const hyperbolic_maxwell_2d_coordinates xy = {0};
    const hyperbolic_maxwell_2d_parameters p = {.c=1, .chi=0.5, .gamma=0.5};
    const hyperbolic_maxwell_2d_state u = {0};
    hyperbolic_maxwell_2d_gradient du = {0};
    hyperbolic_maxwell_2d_diffusive_flux x = {.diffusive_flux_phi=7, .diffusive_flux_psi=7};
    hyperbolic_maxwell_2d_diffusive_flux y = {.diffusive_flux_phi=-11, .diffusive_flux_psi=-11};
    if (!hyperbolic_maxwell_2d_parameters_valid(&p) ||
        !hyperbolic_maxwell_2d_state_valid(&u)) return 1;
    hyperbolic_maxwell_2d_x_diffusive_flux(&xy, &p, &u, &du, &x);
    hyperbolic_maxwell_2d_y_diffusive_flux(&xy, &p, &u, &du, &y);
    printf("x output: phi=%g, psi=%g\ny output: phi=%g, psi=%g\n",
           x.diffusive_flux_phi, x.diffusive_flux_psi, y.diffusive_flux_phi, y.diffusive_flux_psi);
    return !(x.diffusive_flux_phi == 0 && x.diffusive_flux_psi == 7 &&
             y.diffusive_flux_phi == 0 && y.diffusive_flux_psi == -11);
}
