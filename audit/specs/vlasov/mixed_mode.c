/* Compile with Lanyon's unchanged 1x1v P1 implementation in the include path. */
#include <stdio.h>
#include <math.h>
#define main lanyon_main
#include "es_vlasov_1x1v_dg_p1.c"
#undef main

int main(void) {
    const es_vlasov_1x1v_coordinates c = {.x = 0, .vx = 1};
    const es_vlasov_1x1v_parameters p = {.q = 1, .m = 1};
    const es_vlasov_1x1v_p1_modal_dg_state u = {
        .dg_state_f_0 = 2, .dg_state_f_1 = 1, .dg_state_Ex_0 = 1
    };
    if (!es_vlasov_1x1v_parameters_valid(&p)) return 1;
    es_vlasov_1x1v_p1_modal_dg_volume_integral v = {0};
    es_vlasov_1x1v_p1_modal_dg_vx_volume_integral(&c, &p, &u, &v);

    /* Independent two-point Gauss rule in each direction. The flux and
       the test-function derivative are both independent of eta. */
    double reference = 0;
    for (int sign = -1; sign <= 1; sign += 2) {
        const double xi = sign / sqrt(3.0);
        const es_vlasov_1x1v_state state = {.f = 2 + xi, .Ex = 1};
        es_vlasov_1x1v_flux flux = {0};
        if (!es_vlasov_1x1v_state_valid(&state)) return 2;
        es_vlasov_1x1v_vx_flux(&c, &p, &state, &flux);
        reference += 2 * xi * flux.flux_f;
    }
    printf("Vlasov P1 velocity mode 3 in C = %.17g, Gauss reference = %.17g\n",
           v.dg_volume_integral_f_3, reference);
    return !(v.dg_volume_integral_f_3 == 0 && fabs(reference - 4.0 / 3.0) < 1e-13);
}
