#include "jet_model.hpp"

#include <cstdlib>
#include <iostream>
#include <stdexcept>
#include <string>

namespace {

double parse_double(const char* raw, const std::string& name) {
    char* end = nullptr;
    const double value = std::strtod(raw, &end);
    if (end == raw || *end != '\0') {
        throw std::invalid_argument("invalid numeric value for " + name + ": " + raw);
    }
    return value;
}

void usage(const char* argv0) {
    std::cerr
        << "Usage: " << argv0 << " --output jet.dat [parameter options]\n"
        << "Required parameters are supplied as named numeric options:\n"
        << "  --mass-1e6-msun --ion-temperature-k --electron-temperature-k --beta\n"
        << "  --mass-loss-edd --half-opening-angle-deg --viewing-angle-deg\n"
        << "  --lorentz-factor --z0-rs --p --epsilon-e --epsilon-b --xi-e\n";
}

}  // namespace

int main(int argc, char** argv) {
    JetParameters params;
    std::string output = "jet.dat";

    try {
        for (int i = 1; i < argc; ++i) {
            const std::string arg = argv[i];
            if (arg == "--help" || arg == "-h") {
                usage(argv[0]);
                return 0;
            }
            if (i + 1 >= argc) {
                throw std::invalid_argument("missing value for " + arg);
            }
            const char* value = argv[++i];
            if (arg == "--output") {
                output = value;
            } else if (arg == "--mass-1e6-msun") {
                params.mass_1e6_msun = parse_double(value, arg);
            } else if (arg == "--ion-temperature-k") {
                params.ion_temperature_k = parse_double(value, arg);
            } else if (arg == "--electron-temperature-k") {
                params.electron_temperature_k = parse_double(value, arg);
            } else if (arg == "--beta") {
                params.beta = parse_double(value, arg);
            } else if (arg == "--mass-loss-edd") {
                params.mass_loss_edd = parse_double(value, arg);
            } else if (arg == "--half-opening-angle-deg") {
                params.half_opening_angle_deg = parse_double(value, arg);
            } else if (arg == "--viewing-angle-deg") {
                params.viewing_angle_deg = parse_double(value, arg);
            } else if (arg == "--lorentz-factor") {
                params.lorentz_factor = parse_double(value, arg);
            } else if (arg == "--z0-rs") {
                params.z0_rs = parse_double(value, arg);
            } else if (arg == "--p") {
                params.p = parse_double(value, arg);
            } else if (arg == "--epsilon-e") {
                params.epsilon_e = parse_double(value, arg);
            } else if (arg == "--epsilon-b") {
                params.epsilon_b = parse_double(value, arg);
            } else if (arg == "--xi-e") {
                params.xi_e = parse_double(value, arg);
            } else {
                throw std::invalid_argument("unknown option: " + arg);
            }
        }

        const JetResult result = compute_jet_spectrum(params);
        write_spectrum(output, result.spectrum);
        std::cout << "Jet power = " << std::scientific << result.jet_power_erg_s << '\n';
        std::cout << "Created spectrum file: " << output << '\n';
    } catch (const std::exception& exc) {
        std::cerr << "jet: " << exc.what() << '\n';
        usage(argv[0]);
        return 1;
    }
    return 0;
}
