class_name OnlineServices
extends RefCounted

# Integration boundaries. No plugin is loaded and no transport exists in 1.0.
const FLAGS := {"play_games":false, "saved_games":false, "firebase_auth":false,
	"firestore":false, "app_check":false, "ranking":false, "nickname":false, "sync":false}
const CACHE_SECONDS := 300
const LIMIT := 100

class Identity:
	func play_games_sign_in() -> Error:
		return ERR_UNAVAILABLE
	func firebase_exchange(_server_code: String) -> Error:
		return ERR_UNAVAILABLE
	func attest() -> Error:
		return ERR_UNAVAILABLE

class Cloud:
	func upload(_payload: Dictionary, _revision: String) -> Error:
		return ERR_UNAVAILABLE
	func download() -> Error:
		return ERR_UNAVAILABLE

class Ranking:
	var cached_at := -1
	var cached := {}
	func query_top_and_position(_uid: String) -> Error:
		return ERR_UNAVAILABLE
	func submit(_uid: String, _nickname: String, _score: int) -> Error:
		return ERR_UNAVAILABLE
	func fresh(now: int) -> bool:
		return cached_at>=0 and now>=cached_at and now-cached_at<CACHE_SECONDS and not cached.is_empty()

static func valid_name(value: String) -> bool:
	var re := RegEx.create_from_string("^[A-Za-z0-9_]{3,16}$")
	return value==value.strip_edges() and re.search(value)!=null

static func queue_best(store: Archive, uid: String, nickname: String) -> Error:
	if not FLAGS.ranking or not FLAGS.nickname or not FLAGS.firestore:
		return ERR_UNAVAILABLE
	if uid.is_empty() or not valid_name(nickname):
		return ERR_INVALID_PARAMETER
	var stats := store.stats()
	if stats.games==0:
		return ERR_DOES_NOT_EXIST
	store.sql("INSERT INTO online_pending(uid,score) VALUES(?,?) ON CONFLICT(uid) DO UPDATE SET score=excluded.score, attempts=0 WHERE excluded.score>score",[uid,stats.best])
	return ERR_CANT_CREATE if store.broken else OK

static func history_page(store: Archive, cursor := {}) -> Dictionary:
	var rows := store.recent(cursor,100)
	return {"version":1,"records":rows,"cursor":rows.back() if rows.size()==100 else {},
		"totals":store.stats(),"prefs":store.prefs.duplicate(),"active":store.active()}

static func merge_records(local: Array, remote: Array) -> Dictionary:
	var records := {}
	var conflicts := []
	for entry in local+remote:
		if records.has(entry.id) and records[entry.id]!=entry:
			conflicts.append(entry.id)
		else:
			records[entry.id] = entry
	return {"records":records.values(),"conflicts":conflicts}

static func resolve_active(local: Dictionary, remote: Dictionary, closed_ids: Dictionary) -> Dictionary:
	var choices := []
	for item in [local,remote]:
		if item and not closed_ids.has(item.id) and not choices.has(item):
			choices.append(item)
	if choices.size()<2:
		return {"selected":{} if choices.is_empty() else choices.front()}
	# A pending intent must first be resolved by Session, even on a fork.
	if local.intent!=null or remote.intent!=null:
		return {"resolve_first":choices}
	if local.id==remote.id and local.state.score!=remote.state.score:
		return {"selected":local if local.state.score>remote.state.score else remote}
	return {"conflict":choices}
