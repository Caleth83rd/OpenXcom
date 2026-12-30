/*
 * XCOM From the Dark: per-body ruleset for the multi-globe design.
 * Part of OpenXcom; licensed GPL v3 or later.
 */
#include "RuleBody.h"
#include "../Geoscape/Globe.h"

namespace OpenXcom
{

/**
 * Creates a blank body with Earth-like defaults.
 * @param id Unique body ID.
 */
RuleBody::RuleBody(const std::string &id) : _id(id), _radiusKm(6371.0),
	_oceanColor(0), _countryLabelColor(0), _lineColor(0), _cityLabelColor(0), _baseLabelColor(0), _oceanShading(true)
{
}

/**
 * Loads the body from YAML.
 * RuleGlobe::load writes the shared Globe color statics, so they are captured
 * into this body afterwards and the statics are restored for the other bodies.
 * @param reader YAML reader.
 * @param mod Mod, passed on to the globe loader.
 */
void RuleBody::load(const YAML::YamlNodeReader &reader, Mod *mod)
{
	reader.tryRead("radiusKm", _radiusKm);

	const Uint8 oceanColor = Globe::OCEAN_COLOR;
	const bool oceanShading = Globe::OCEAN_SHADING;
	const Uint8 countryColor = Globe::COUNTRY_LABEL_COLOR;
	const Uint8 lineColor = Globe::LINE_COLOR;
	const Uint8 cityColor = Globe::CITY_LABEL_COLOR;
	const Uint8 baseColor = Globe::BASE_LABEL_COLOR;

	if (const auto &globeReader = reader["globe"])
	{
		_globe.load(globeReader, mod);
	}

	_oceanColor = Globe::OCEAN_COLOR;
	_oceanShading = Globe::OCEAN_SHADING;
	_countryLabelColor = Globe::COUNTRY_LABEL_COLOR;
	_lineColor = Globe::LINE_COLOR;
	_cityLabelColor = Globe::CITY_LABEL_COLOR;
	_baseLabelColor = Globe::BASE_LABEL_COLOR;

	Globe::OCEAN_COLOR = oceanColor;
	Globe::OCEAN_SHADING = oceanShading;
	Globe::COUNTRY_LABEL_COLOR = countryColor;
	Globe::LINE_COLOR = lineColor;
	Globe::CITY_LABEL_COLOR = cityColor;
	Globe::BASE_LABEL_COLOR = baseColor;
}

}
