#ifndef JET_MODEL_HPP
#define JET_MODEL_HPP

#include <string>
#include <vector>

struct JetParameters {
    double mass_1e6_msun = 3.2e2;
    double ion_temperature_k = 6.3e11;
    double electron_temperature_k = 1.0e9;
    double beta = 0.9;
    double mass_loss_edd = 3.0e-7;
    double half_opening_angle_deg = 5.73;
    double viewing_angle_deg = 30.0;
    double lorentz_factor = 10.0;
    double z0_rs = 10.0;
    double p = 2.2;
    double epsilon_e = 0.1;
    double epsilon_b = 0.01;
    double xi_e = 0.1;
};

struct SpectrumPoint {
    double log_nu_hz = 0.0;
    double log_nu_lnu_erg_s = 0.0;
};

struct JetResult {
    std::vector<SpectrumPoint> spectrum;
    double jet_power_erg_s = 0.0;
};

JetResult compute_jet_spectrum(const JetParameters& params);
void write_spectrum(const std::string& path, const std::vector<SpectrumPoint>& spectrum);

#endif
