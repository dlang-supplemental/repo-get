module repoget.forge;

import std.file;
import std.path;
import std.string;
import std.algorithm;
import std.regex;
import std.process;
import std.stdio;
import kdl;

/// KDL-backed forge metadata profile (issues/PRs/discussions tooling).
struct ForgeProfile {
	string name;
	string[] matchers;
	string cli;
	string[] checkCmd;
	string[] listIssuesCmd;
	string[] listPrsCmd;
	bool graphql;
	int minIntervalMs = 1000;
	int on429BackoffS = 60;
}

private string forgeCachePath() {
	string home = environment.get("HOME", environment.get("USERPROFILE", "."));
	return buildPath(home, ".dlang-supplemental", "repo-get", "forge-profiles.kdl");
}

class ForgeProfileManager {
	private ForgeProfile[string] profiles;
	private static const string DEFAULT_KDL = import("forge-profiles.kdl");

	this() {
		loadAll();
	}

	void loadAll() {
		parseKdlProfiles(DEFAULT_KDL);
		auto cache = forgeCachePath();
		if (exists(cache)) {
			try { parseKdlProfiles(readText(cache)); } catch (Exception e) {
				writeln("Warning: Failed to parse cached forge profiles: ", e.msg);
			}
		}
	}

	private void parseKdlProfiles(string content) {
		auto doc = parseKdl(content);
		foreach (ref node; doc.nodes) {
			if (node.name != "forge" || node.arguments.length == 0) continue;
			ForgeProfile p;
			p.name = node.arguments[0].asString;
			foreach (ref child; node.children) {
				string[] vals;
				foreach (ref arg; child.arguments) {
					if (arg.kind == KdlValueKind.string_)
						vals ~= arg.asString;
				}
				if (child.name == "matcher") p.matchers = vals;
				else if (child.name == "cli" && vals.length) p.cli = vals[0];
				else if (child.name == "check") p.checkCmd = vals;
				else if (child.name == "list-issues") p.listIssuesCmd = vals;
				else if (child.name == "list-prs") p.listPrsCmd = vals;
				else if (child.name == "graphql" && child.arguments.length) {
					if (child.arguments[0].kind == KdlValueKind.bool_)
						p.graphql = child.arguments[0].asBool;
					else
						p.graphql = vals.length && vals[0] == "true";
				} else if (child.name == "rate_limit") {
					foreach (ref rl; child.children) {
						if (rl.name == "min_interval_ms" && rl.arguments.length)
							p.minIntervalMs = cast(int) rl.arguments[0].asInt;
						else if (rl.name == "on_429_backoff_s" && rl.arguments.length)
							p.on429BackoffS = cast(int) rl.arguments[0].asInt;
					}
				}
			}
			profiles[p.name] = p;
		}
	}

	/// Resolve forge profile from host or remote URL. Returns init if none.
	ForgeProfile findForge(string hostOrUrl) {
		foreach (name, profile; profiles) {
			foreach (m; profile.matchers) {
				if (!matchFirst(hostOrUrl, regex(m)).empty)
					return profile;
			}
		}
		if ("github" in profiles) return profiles["github"];
		return ForgeProfile.init;
	}

	bool isCliAvailable(ForgeProfile p) {
		if (p.checkCmd.length == 0) return true;
		try { return execute(p.checkCmd).status == 0; }
		catch (Exception) { return false; }
	}
}

private ForgeProfileManager _forgeManager;

ForgeProfileManager getForgeManager() {
	if (_forgeManager is null) _forgeManager = new ForgeProfileManager();
	return _forgeManager;
}

/// Resolve forge profile from host or remote URL.
ForgeProfile getForge(string hostOrUrl) {
	return getForgeManager().findForge(hostOrUrl);
}
