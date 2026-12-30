#pragma once
/*
 * XCOM From the Dark: per-body ruleset for the multi-globe design.
 * Part of OpenXcom; licensed GPL v3 or later.
 */
#include <string>
#include <SDL_stdinc.h>
#include "RuleGlobe.h"
#include "../Engine/Yaml.h"

namespace OpenXcom
{

class Mod;

/**
 * One world (planet or moon): its own globe data, label colors and size.
 * Earth keeps using Mod::getGlobe(); other bodies come from the "bodies:" list.
 */
class RuleBody
{
private:
	std::string _id;
	double _radiusKm;
	RuleGlobe _globe;
	Uint8 _oceanColor, _countryLabelColor, _lineColor, _cityLabelColor, _baseLabelColor;
	bool _oceanShading;
public:
	/// Creates a blank body.
	explicit RuleBody(const std::string &id);
	RuleBody(const RuleBody &) = delete;
	RuleBody &operator=(const RuleBody &) = delete;
	/// Loads the body from YAML.
	void load(const YAML::YamlNodeReader &reader, Mod *mod);
	/// Gets the body's unique ID.
	const std::string &getId() const { return _id; }
	/// Gets the body's radius in kilometres.
	double getRadiusKm() const { return _radiusKm; }
	/// Gets the body's globe rules.
	RuleGlobe *getGlobe() { return &_globe; }
	const RuleGlobe *getGlobe() const { return &_globe; }
	Uint8 getOceanColor() const { return _oceanColor; }
	bool getOceanShading() const { return _oceanShading; }
	Uint8 getCountryLabelColor() const { return _countryLabelColor; }
	Uint8 getLineColor() const { return _lineColor; }
	Uint8 getCityLabelColor() const { return _cityLabelColor; }
	Uint8 getBaseLabelColor() const { return _baseLabelColor; }
};

}
