#include "jet_model.hpp"

#include <array>
#include <cmath>
#include <fstream>
#include <iomanip>
#include <stdexcept>

namespace {

constexpr double pi_model = 3.1416;

// Polynomial approximation to the Euler gamma function used by the
// synchrotron power-law emissivity and absorption coefficients.
double gamma_approx(double x) {
    static constexpr std::array<double, 11> a = {
        0.0000677106, -0.0003442342, 0.0015397681, -0.0024467480,
        0.0109736958, -0.0002109075, 0.0742379071, 0.0815782188,
        0.4118402518, 0.422784337, 1.0};
    if (x <= 0.0) {
        return -1.0;
    }
    double y = x;
    double t = 1.0;
    if (y <= 1.0) {
        t = 1.0 / (y * (y + 1.0));
        y += 2.0;
    } else if (y <= 2.0) {
        t = 1.0 / y;
        y += 1.0;
    } else if (y <= 3.0) {
        t = 1.0;
    } else {
        while (y > 3.0) {
            y -= 1.0;
            t *= y;
        }
    }

    double s = a[0];
    const double u = y - 2.0;
    for (int i = 0; i < 10; ++i) {
        s = s * u + a[i + 1];
    }
    return s * t;
}

// Modified Bessel function I_n(x). The thermal synchrotron formula uses
// Bessel functions for relativistic Maxwellian electrons.
double bessel_i_approx(int n, double x) {
    static constexpr std::array<double, 7> a = {
        1.0, 3.5156229, 3.0899424, 1.2067492, 0.2659732, 0.0360768, 0.0045813};
    static constexpr std::array<double, 7> b = {
        0.5, 0.87890594, 0.51498869, 0.15084934, 0.02658773, 0.00301532, 0.00032411};
    static constexpr std::array<double, 9> c = {
        0.39894228, 0.01328592, 0.00225319, -0.00157565, 0.00916281,
        -0.02057706, 0.02635537, -0.01647663, 0.00392377};
    static constexpr std::array<double, 9> d = {
        0.39894228, -0.03988024, -0.00362018, 0.00163801, -0.01031555,
        0.02282967, -0.02895312, 0.01787654, -0.00420059};

    if (n < 0) {
        n = -n;
    }
    const double t_abs = std::abs(x);
    double p = 0.0;
    if (n != 1) {
        if (t_abs < 3.75) {
            const double y = (x / 3.75) * (x / 3.75);
            p = a[6];
            for (int i = 5; i >= 0; --i) {
                p = p * y + a[i];
            }
        } else {
            const double y = 3.75 / t_abs;
            p = c[8];
            for (int i = 7; i >= 0; --i) {
                p = p * y + c[i];
            }
            p = p * std::exp(t_abs) / std::sqrt(t_abs);
        }
    }
    if (n == 0) {
        return p;
    }

    const double q = p;
    if (t_abs < 3.75) {
        const double y = (x / 3.75) * (x / 3.75);
        p = b[6];
        for (int i = 5; i >= 0; --i) {
            p = p * y + b[i];
        }
        p *= t_abs;
    } else {
        const double y = 3.75 / t_abs;
        p = d[8];
        for (int i = 7; i >= 0; --i) {
            p = p * y + d[i];
        }
        p = p * std::exp(t_abs) / std::sqrt(t_abs);
    }
    if (x < 0.0) {
        p = -p;
    }
    if (n == 1) {
        return p;
    }
    if (x + 1.0 == 1.0) {
        return 0.0;
    }

    const double y = 2.0 / t_abs;
    double t = 0.0;
    double b1 = 1.0;
    double b0 = 0.0;
    int m = static_cast<int>(std::sqrt(40.0 * n));
    m = 2 * (m + n);
    for (int i = m; i >= 1; --i) {
        p = b0 + i * y * b1;
        b0 = b1;
        b1 = p;
        if (std::abs(b1) > 1.0e10) {
            t *= 1.0e-10;
            b0 *= 1.0e-10;
            b1 *= 1.0e-10;
        }
        if (i == n) {
            t = b0;
        }
    }
    p = t * q / b1;
    if (x < 0.0 && n % 2 == 1) {
        p = -p;
    }
    return p;
}

// Modified Bessel function K_n(x), paired with I_n above for the thermal
// synchrotron emissivity normalization.
double bessel_k_approx(int n, double x) {
    static constexpr std::array<double, 7> a = {
        -0.57721566, 0.4227842, 0.23069756, 0.0348859, 0.00262698, 0.0001075, 0.0000074};
    static constexpr std::array<double, 7> b = {
        1.0, 0.15443144, -0.67278579, -0.18156897, -0.01919402, -0.00110404, -0.00004686};
    static constexpr std::array<double, 7> c = {
        1.25331414, -0.07832358, 0.02189568, -0.01062446, 0.00587872, -0.0025154, 0.00053208};
    static constexpr std::array<double, 7> d = {
        1.25331414, 0.23498619, -0.0365562, 0.01504268, -0.00780353, 0.00325614, -0.00068245};

    if (n < 0) {
        n = -n;
    }
    if (x < 0.0) {
        x = -x;
    }
    if (x + 1.0 == 1.0) {
        return 1.0e35;
    }

    double p = 0.0;
    if (n != 1) {
        if (x <= 2.0) {
            const double y = x * x / 4.0;
            p = a[6];
            for (int i = 5; i >= 0; --i) {
                p = p * y + a[i];
            }
            p = p - bessel_i_approx(0, x) * std::log(x / 2.0);
        } else {
            const double y = 2.0 / x;
            p = c[6];
            for (int i = 5; i >= 0; --i) {
                p = p * y + c[i];
            }
            p = p * std::exp(-x) / std::sqrt(x);
        }
    }
    if (n == 0) {
        return p;
    }

    double b0 = p;
    if (x <= 2.0) {
        const double y = x * x / 4.0;
        p = b[6];
        for (int i = 5; i >= 0; --i) {
            p = p * y + b[i];
        }
        p = p / x + bessel_i_approx(1, x) * std::log(x / 2.0);
    } else {
        const double y = 2.0 / x;
        p = d[6];
        for (int i = 5; i >= 0; --i) {
            p = p * y + d[i];
        }
        p = p * std::exp(-x) / std::sqrt(x);
    }
    if (n == 1) {
        return p;
    }

    double b1 = p;
    const double y = 2.0 / x;
    for (int i = 1; i <= n - 1; ++i) {
        p = b0 + i * y * b1;
        b0 = b1;
        b1 = p;
    }
    return p;
}

// Three-point Lagrange interpolation table for the pitch-angle averaged
// synchrotron kernel at small argument.
double lagrange_synchrotron(double x) {
    static constexpr std::array<double, 20> x0 = {
        0.0, 0.2, 0.4, 0.6, 0.8, 1.0, 1.2, 1.4, 1.6, 1.8,
        2.0, 2.5, 3.0, 4.0, 5.0, 6.0, 7.0, 8.0, 9.0, 10.0};
    static constexpr std::array<double, 20> y0 = {
        2.531, 1.585, 1.170, 0.891, 0.690, 0.537, 0.425, 0.338, 0.271, 0.215,
        0.172, 0.097, 0.056, 0.019, 0.0068, 0.0024, 0.00087, 0.00031, 0.000112, 0.000040};

    int i = 0;
    while (true) {
        if (x < 0.5 * (x0[i + 1] + x0[i + 2])) {
            break;
        }
        if (x >= 0.5 * (x0[17] + x0[18])) {
            i = 17;
            break;
        }
        ++i;
    }

    double y = 0.0;
    for (int j = i; j <= i + 2; ++j) {
        double p2 = 1.0;
        for (int k = i; k <= i + 2; ++k) {
            if (j != k) {
                p2 *= (x - x0[k]) / (x0[j] - x0[k]);
            }
        }
        y += p2 * y0[j];
    }
    return y;
}

// Synchrotron kernel used when integrating over a power-law electron
// distribution; large arguments use the asymptotic expansion.
double synchrotron_kernel(double x, double divisor) {
    if (x < 10.0) {
        return lagrange_synchrotron(x);
    }
    return std::sqrt(3.1416 / 2.0 * std::exp(-x) * std::pow(x, -1.0 / 6.0) *
                     (1.0 + 43.0 / 72.0 / x - 17375.0 / 10368.0 / x / x)) /
           divisor;
}

void validate(const JetParameters& p) {
    if (p.mass_1e6_msun <= 0.0) {
        throw std::invalid_argument("mass_1e6_msun must be positive");
    }
    if (p.ion_temperature_k <= 0.0 || p.electron_temperature_k <= 0.0) {
        throw std::invalid_argument("temperatures must be positive");
    }
    if (p.beta <= 0.0 || p.beta >= 1.0) {
        throw std::invalid_argument("beta must be between 0 and 1");
    }
    if (p.mass_loss_edd <= 0.0 || p.half_opening_angle_deg <= 0.0 ||
        p.viewing_angle_deg <= 0.0 || p.lorentz_factor <= 1.0 || p.z0_rs <= 0.0) {
        throw std::invalid_argument("jet scale, angle, mass-loss, and Lorentz parameters are out of range");
    }
    if (p.p <= 1.0 || p.epsilon_e <= 0.0 || p.epsilon_b <= 0.0 || p.xi_e <= 0.0) {
        throw std::invalid_argument("electron distribution parameters are out of range");
    }
}

}  // namespace

JetResult compute_jet_spectrum(const JetParameters& params) {
    validate(params);

    constexpr int n_zones = 100;
    constexpr int n_freq = 130;
    // Zone-dependent jet quantities, mostly retaining the names from the
    // original Fortran code:
    // z: distance along the conical jet; rho: preshock mass density.
    // gamin/gamamax/gamac: minimum, maximum, and cooling electron Lorentz factors.
    // densh: shocked proton number density; nth: thermal electron number density.
    // bth: magnetic field coupled to thermal electrons; b: shock-amplified field.
    // nub: nonrelativistic Larmor frequency; numin/nuc: synchrotron frequencies
    // from gamin and gamac; npl0: normalization for injected power-law electrons.
    std::array<double, 201> z{};
    std::array<double, 201> rho{};
    std::array<double, 201> gamin{};
    std::array<double, 201> gamamax{};
    std::array<double, 201> densh{};
    std::array<double, 201> bth{};
    std::array<double, 201> b{};
    std::array<double, 201> gamac{};
    std::array<double, 201> nub{};
    std::array<double, 201> nuc{};
    std::array<double, 201> numin{};
    std::array<double, 201> npl0{};
    std::array<double, 201> nth{};
    // Frequency-grid quantities:
    // nnu is the observed frequency grid; nu is the comoving frequency after
    // removing Doppler boosting; nulu is observed nu L_nu. tau and flux are
    // accumulated optical depth and flux contributions over conical zones.
    std::array<double, 131> nu{};
    std::array<double, 131> nnu{};
    std::array<double, 131> nulu{};
    std::array<double, 131> tau{};
    std::array<double, 131> flux{};

    double m = params.mass_1e6_msun * 1.0e6;
    constexpr double mp = 1.67e-24;
    constexpr double mui = 1.24;
    constexpr double mue = 1.13;

    const double ti = params.ion_temperature_k;
    const double te = params.electron_temperature_k;
    const double beta = params.beta;

    // Basic jet scales and kinematics. dotmj is the jet mass-loss rate in
    // Eddington units, fai is the jet half-opening angle, seta is the viewing
    // angle, and delta is the Doppler beaming factor.
    const double rs = 2.0 * 6.672e-8 * 1.989e33 * m / 9.0e20;
    const double dotme = 1.39e18 * m;
    const double dotmj = params.mass_loss_edd * dotme;
    const double fai = params.half_opening_angle_deg / 57.3;
    const double seta = params.viewing_angle_deg / 57.3;
    const double gamaj = params.lorentz_factor;
    const double z0 = params.z0_rs * rs;
    const double vj = 3.0e10 * std::sqrt(1.0 - 1.0 / gamaj / gamaj);
    const double delta = 1.0 / (gamaj - std::sqrt(gamaj * gamaj - 1.0) * std::cos(seta));
    const double p = params.p;
    const double epse = params.epsilon_e;
    const double epsb = params.epsilon_b;
    const double xi = params.xi_e;
    const double gamash = std::sqrt((gamaj * gamaj + 1.0) / 2.0);

    for (int j = 1; j <= n_freq; ++j) {
        flux[j] = 0.0;
    }

    for (int i = 1; i <= n_zones; ++i) {
        z[0] = z0;
        z[i] = z0 + std::pow(10.0, 0.078 * i) * rs;
        rho[i] = dotmj / 3.14 / z[i] / z[i] / fai / fai / vj;
        nth[i] = rho[i] / mp;
        // Blandford-McKee shock compression estimate for the post-shock
        // proton density, called n_2 in the original notes.
        densh[i] = (4.0 * gamash + 3.0) * rho[i] / mp;
    }

    double jet_power = 0.0;
    for (int i = 1; i <= n_zones; ++i) {
        // Thermal magnetic field from the gas pressure and beta = P_gas/P_total.
        bth[i] = std::sqrt(8.0 * 3.14 * (1.0 - beta) / beta * 1.38e-16 * rho[i] / mp *
                           (ti / mui + te / mue));
        // Kinetic plus internal plus magnetic energy flux carried by the jet.
        jet_power = dotmj / rho[i] * gamaj * gamaj *
                    (bth[i] * bth[i] / 8.0 / 3.14 + rho[i] * ti * 8.3e7 + rho[i] * 9.0e20);
        // Shock-amplified tangled magnetic field: epsilon_b is the fraction of
        // post-shock internal energy density stored in magnetic field.
        b[i] = std::sqrt(8.0 * 3.14 * epsb * (gamash - 1.0) * densh[i] * mp) * 3.0e10;
        nub[i] = 2.8e6 * b[i];
        // Maximum Lorentz factor for electrons accelerated by reconnection.
        gamamax[i] =
            0.1 * std::sqrt(std::sqrt(1.0e4 / 1.0e4)) * std::sqrt(1.0 / 4.8e-10 / bth[i]) *
            9.1e-28 * 9.0e20 / 4.8e-10;

        // Minimum Lorentz factor for shock-accelerated electrons. epsilon_e
        // sets the electron energy share and xi the accelerated-electron fraction.
        if (p > 2.01) {
            gamin[i] = (p - 2.0) / (p - 1.0) * 1838.0 * (gamash - 1.0) * epse / xi;
        } else {
            gamin[i] = std::pow((2.0 - p) / (p - 1.0) * 1838.0 * (gamash - 1.0) * epse / xi *
                                    std::pow(gamamax[i], p - 2.0),
                                1.0 / (p - 1.0));
        }

        numin[i] = 0.45 * gamin[i] * gamin[i] * nub[i];
        // Cooling Lorentz factor: electrons above gamac cool within the local
        // dynamical scale, steepening the power-law distribution by one.
        gamac[i] = 2.4e19 / b[i] / b[i] / z[i];
        const double filling_factor = 0.1;
        // Normalization for injected nonthermal electrons in the shocked sheet.
        npl0[i] = xi * densh[i] * std::pow(gamin[i], p - 1.0) * filling_factor;

        for (int j = 1; j <= n_freq; ++j) {
            nnu[j] = std::pow(10.0, 8.1 + 0.1 * j);
            nu[j] = nnu[j] / delta;

            // Thermal synchrotron emissivity from a relativistic Maxwellian.
            // jth is per steradian; ath follows from Kirchhoff's law j_nu/B_nu.
            const double setae = 1.686e-10 * te;
            const double xx = 5.29e-12 * nu[j] / setae / setae / std::sqrt(rho[i]) /
                              std::sqrt((1.0 - beta) / beta) / std::sqrt(ti / mui + te / mue);
            const double fxx =
                4.0505 / std::pow(xx, 1.0 / 6.0) *
                (1.0 + 0.4 / std::pow(xx, 0.25) + 0.5316 / std::sqrt(xx)) *
                std::exp(-1.8899 * std::pow(xx, 0.33333333333));
            const double fk2 = bessel_k_approx(2, 1.0 / setae);
            const double jth = nth[i] * 7.68e-30 / std::sqrt(3.0) * nu[j] * fxx / fk2;

            double bnu = 0.0;
            if (4.8e-11 * nu[j] / te > 1.0e-4) {
                bnu = 1.47e-47 * nu[j] * nu[j] * nu[j] / (std::exp(4.8e-11 * nu[j] / te) - 1.0);
            } else {
                bnu = 1.47e-47 * nu[j] * nu[j] * nu[j] / (4.8e-11 * nu[j] / te);
            }
            const double ath = jth / bnu;
            nuc[i] = 0.45 * gamac[i] * gamac[i] * nub[i];

            // Nonthermal synchrotron emissivity for a broken power-law electron
            // distribution. gamac < gamin is the fast-cooling branch; otherwise
            // electrons cool only above the cooling break.
            double pp = 0.0;
            double npl = 0.0;
            double jpl1 = 0.0;
            double jpl2 = 0.0;
            double jpl = 0.0;
            if (gamac[i] < gamin[i]) {
                if (nu[j] < 400.0 * numin[i]) {
                    pp = 2.01;
                    npl = npl0[i] * (p - 1.0) * gamac[i] * std::pow(gamin[i], 1.0 - p);
                    const double x1 = nu[j] / (1.5 * gamac[i] * gamac[i] * nub[i] * 0.5);
                    const double x2 = nu[j] / (1.5 * gamin[i] * gamin[i] * nub[i] * 0.5);
                    const double y1 = synchrotron_kernel(x1, 210.0);
                    const double y2 = synchrotron_kernel(x2, 210.0);
                    const double hn1 = 2.0 * 3.14 * std::sqrt(3.14) *
                                       gamma_approx((pp + 5.0) / 4.0) /
                                       gamma_approx((pp + 7.0) / 4.0);
                    const double cjp1 = 0.5 * npl * std::sqrt(3.0) / 2.0 * 4.8 * 4.8e-20 / 3.0e10;
                    jpl1 = cjp1 * nub[i] * std::pow(2.0 * nu[j] / 3.0 / nub[i], (1.0 - pp) / 2.0) *
                           hn1 * (y2 - y1);
                }
                if (nu[j] > numin[i] / 400.0) {
                    pp = p + 1.0;
                    npl = npl0[i] * (p - 1.0) * gamac[i];
                    const double x21 = nu[j] / (1.5 * gamin[i] * gamin[i] * nub[i] * 0.5);
                    const double x22 = nu[j] / (1.5 * gamamax[i] * gamamax[i] * nub[i] * 0.5);
                    const double y21 = synchrotron_kernel(x21, 210.0);
                    const double y22 = synchrotron_kernel(x22, 210.0);
                    const double hn2 = 2.0 * 3.14 * std::sqrt(3.14) *
                                       gamma_approx((pp + 5.0) / 4.0) /
                                       gamma_approx((pp + 7.0) / 4.0);
                    const double cjp2 = 0.5 * npl * std::sqrt(3.0) / 2.0 * 4.8 * 4.8e-20 / 3.0e10;
                    jpl2 = cjp2 * nub[i] * std::pow(2.0 * nu[j] / 3.0 / nub[i], (1.0 - pp) / 2.0) *
                           hn2 * (y22 - y21);
                }
                jpl = (jpl1 + jpl2) / 4.0 / pi_model;
                if (nu[j] < numin[i]) {
                    pp = 2.01;
                    npl = npl0[i] * (p - 1.0) * gamac[i] * std::pow(gamin[i], 1.0 - p);
                } else {
                    pp = p + 1.0;
                    npl = npl0[i] * (p - 1.0) * gamac[i];
                }
            } else {
                if (nu[j] < 200.0 * nuc[i]) {
                    pp = p;
                    npl = npl0[i] * (p - 1.0);
                    const double x1 = nu[j] / (1.5 * gamin[i] * gamin[i] * nub[i] * 0.5);
                    const double x2 = nu[j] / (1.5 * gamac[i] * gamac[i] * nub[i] * 0.5);
                    const double y1 = synchrotron_kernel(x1, 110.0);
                    const double y2 = synchrotron_kernel(x2, 110.0);
                    const double hn1 = 2.0 * 3.14 * std::sqrt(3.14) *
                                       gamma_approx((pp + 5.0) / 4.0) /
                                       gamma_approx((pp + 7.0) / 4.0);
                    const double cjp1 = 0.5 * npl * std::sqrt(3.0) / 2.0 * 4.8 * 4.8e-20 / 3.0e10;
                    jpl1 = cjp1 * nub[i] * std::pow(2.0 * nu[j] / 3.0 / nub[i], (1.0 - pp) / 2.0) *
                           hn1 * (y2 - y1);
                }
                if (nu[j] > nuc[i] / 200.0) {
                    pp = p + 1.0;
                    npl = npl0[i] * (p - 1.0) * gamac[i];
                    const double x21 = nu[j] / (1.5 * gamac[i] * gamac[i] * nub[i] * 0.5);
                    const double x22 = nu[j] / (1.5 * gamamax[i] * gamamax[i] * nub[i] * 0.5);
                    const double y21 = synchrotron_kernel(x21, 110.0);
                    const double y22 = synchrotron_kernel(x22, 110.0);
                    const double hn2 = 2.0 * pi_model * std::sqrt(3.14) *
                                       gamma_approx((pp + 5.0) / 4.0) /
                                       gamma_approx((pp + 7.0) / 4.0);
                    const double cjp2 = 0.5 * npl * std::sqrt(3.0) / 2.0 * 4.8 * 4.8e-20 / 3.0e10;
                    jpl2 = cjp2 * nub[i] * std::pow(2.0 * nu[j] / 3.0 / nub[i], (1.0 - pp) / 2.0) *
                           hn2 * (y22 - y21);
                }
                jpl = (jpl1 + jpl2) / 4.0 / pi_model;
                if (nu[j] < nuc[i]) {
                    pp = p;
                    npl = npl0[i] * (p - 1.0);
                } else {
                    pp = p + 1.0;
                    npl = npl0[i] * (p - 1.0) * gamac[i];
                }
            }

            // Power-law self-absorption coefficient and source function for the
            // combined thermal plus nonthermal emission.
            const double capl = std::sqrt(3.0 * pi_model) / 8.0 * std::pow(3.0, pp / 2.0) *
                                (pp - 1.0) / 9.1e-28 *
                                gamma_approx((3.0 * pp + 2.0) / 12.0) *
                                gamma_approx((3.0 * pp + 22.0) / 12.0) *
                                gamma_approx((6.0 + pp) / 4.0) / gamma_approx((8.0 + pp) / 4.0);
            const double apl =
                capl * 7.68e-30 * npl * std::pow(nub[i] / nu[j], (pp + 4.0) / 2.0) / nu[j];
            const double source = ((1.0 - xi) * jth + jpl) / (ath + apl);
            tau[j] = (apl + ath) * z[i] * fai / std::sin(seta);
            const double area = 2.0 * (z[i] * fai) * (z[i] - z[i - 1]);
            // Add this conical slice using the transfer factor 1-exp(-tau),
            // with the thin-limit form to avoid cancellation at small tau.
            if (tau[j] > 1.0e-3) {
                flux[j] += area * source * (1.0 - std::exp(-tau[j]));
            } else {
                flux[j] += area * source * tau[j];
            }
            // Observed isotropic-equivalent luminosity: L_obs(nu_obs) =
            // delta^3 L'(nu_obs/delta).
            nulu[j] = nu[j] * flux[j] * std::pow(delta, 3.0);
        }
    }

    JetResult result;
    result.jet_power_erg_s = jet_power;
    result.spectrum.reserve(n_freq);
    for (int kk = 1; kk <= n_freq; ++kk) {
        result.spectrum.push_back({std::log10(nnu[kk]), std::log10(nulu[kk])});
    }
    return result;
}

void write_spectrum(const std::string& path, const std::vector<SpectrumPoint>& spectrum) {
    std::ofstream out(path);
    if (!out) {
        throw std::runtime_error("cannot open output spectrum: " + path);
    }
    out << std::uppercase << std::scientific << std::setprecision(5);
    for (const auto& point : spectrum) {
        out << std::setw(15) << point.log_nu_hz << std::setw(15) << point.log_nu_lnu_erg_s << '\n';
    }
}
