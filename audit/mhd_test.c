/* The three 2D implementations share the same source speed interface. */
#include <stdio.h>
#define main upstream_main
#include "mhd_variant.c"
#undef main

int main(void) {
    const ideal_mhd_2d_coordinates xy = {0};
    const ideal_mhd_2d_parameters params = {.gas_gamma=1.4};
    const ideal_mhd_2d_state u = {.rho=1, .energy=1};
    ideal_mhd_2d_source_speed speed = {.mu7=7, .mu8=11};
    if (!ideal_mhd_2d_parameters_valid(&params) || !ideal_mhd_2d_state_valid(&u)) return 1;
    ideal_mhd_2d_source_speed_estimate(&xy, &params, &u, &speed);
    printf("source speed output: mu7=%g, mu8=%g\n", speed.mu7, speed.mu8);
    return !(speed.mu7 == 0 && speed.mu8 == 11);
}
