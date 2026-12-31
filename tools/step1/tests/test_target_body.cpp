// Headless checks for the Target body field and cross-body distance.
// Built by run_geometry_tests.sh against the real (patched) Target.h and the real
// Target::getDistance(lon, lat) body extracted from Target.cpp. Nothing else from the engine.
#include <cmath>
#include <cstdio>
#include <string>
#include "src/Savegame/Target.h"

static bool AreSame(double a, double b) { return std::fabs(a - b) < 1e-9; }

namespace OpenXcom {
Target::Target() : _lon(0), _lat(0), _id(0) {}
Target::~Target() {}
void Target::load(const YAML::YamlNodeReader &) {}
void Target::save(YAML::YamlNodeWriter) const {}
void Target::saveId(YAML::YamlNodeWriter) const {}
std::string Target::getName(Language *) const { return ""; }
std::string Target::getDefaultName(Language *) const { return ""; }
std::string Target::getMarkerName() const { return ""; }
int Target::getMarkerId() const { return 0; }
double Target::getLongitude() const { return _lon; }
double Target::getLatitude() const { return _lat; }
double Target::getDistance(double lon, double lat) const
#include "getdistance_body.inc"

struct T : Target {
	T(double lo, double la, const char *b = "") { _lon = lo; _lat = la; _body = b; }
	std::string getType() const override { return "T"; }
	int getMarker() const override { return 0; }
};
}

using namespace OpenXcom;
static int fails = 0;
static void check(bool ok, const char *what) { std::printf("%s  %s\n", ok ? "PASS" : "FAIL", what); if (!ok) ++fails; }

int main()
{
	const double q = M_PI / 2;
	T e0(0, 0), e1(q, 0), l0(0, 0, "STR_LUNA"), l1(q, 0, "STR_LUNA"), m0(0, 0, "STR_MARS");

	check(AreSame(e0.getDistance(&e1), q), "Earth to Earth, 90 degrees apart, is pi/2");
	check(AreSame(l0.getDistance(&l1), q), "Luna to Luna, 90 degrees apart, is pi/2");
	check(AreSame(e0.getDistance(&e0), 0.0), "a target is 0 from itself");
	check(e0.getDistance(&l0) == Target::DISTANCE_UNREACHABLE, "Earth to Luna at same coordinates is unreachable");
	check(l0.getDistance(&m0) == Target::DISTANCE_UNREACHABLE, "Luna to Mars is unreachable");
	check(e0.getDistance(&l0) == l0.getDistance(&e0), "cross-body distance is symmetric");
	check(Target::DISTANCE_UNREACHABLE > M_PI, "unreachable exceeds any great-circle distance");
	int asInt = (int)(Target::DISTANCE_UNREACHABLE * 60 * 180 / M_PI);
	check(asInt > 10000 && asInt < 100000, "unreachable converts to a finite int in nautical units");
	check(e0.getBody().empty(), "default body is empty (Earth)");
	l0.setBody("STR_MARS");
	check(l0.getBody() == "STR_MARS", "setBody/getBody round trip");

	std::printf("%s\n", fails ? "RESULT: FAILED" : "RESULT: all passed");
	return fails ? 1 : 0;
}
