class_name Archive
extends RefCounted

var db := SQLite.new()
var broken := false
var config := ConfigFile.new()
var path: String
var prefs := {"sound":true,"dark":false,"color":0}

func open(prefix := "user://jump") -> bool:
	path = prefix+".cfg"
	if config.load(path) == OK:
		for key in prefs:
			var v = config.get_value("settings",key,prefs[key])
			if typeof(v) == typeof(prefs[key]):
				prefs[key] = v
		prefs.color = clampi(prefs.color,0,7)
	db.path = prefix+".db"
	db.verbosity_level = 0
	if not db.open_db():
		broken = true
		return false
	sql("PRAGMA synchronous=FULL")
	var version: int = row("PRAGMA user_version").get("user_version",-1)
	if version < 0 or version > 2:
		broken = true
		return false
	if version == 2:
		return not broken
	sql("BEGIN IMMEDIATE")
	if version == 0:
		sql("CREATE TABLE runs(id TEXT PRIMARY KEY, ended INTEGER NOT NULL, jumps INTEGER NOT NULL, seconds REAL NOT NULL, record INTEGER NOT NULL, schema_version INTEGER DEFAULT 1)")
		sql("CREATE TABLE active(slot INTEGER PRIMARY KEY CHECK(slot=1), id TEXT UNIQUE, state BLOB NOT NULL, intent REAL)")
		sql("CREATE TABLE totals(slot INTEGER PRIMARY KEY, best INTEGER, games INTEGER, jumps INTEGER, seconds REAL, taught INTEGER)")
		sql("INSERT INTO totals VALUES(1,0,0,0,0,0)")
	if version < 2:
		sql("CREATE INDEX IF NOT EXISTS recent ON runs(ended DESC,id DESC)")
		sql("CREATE TABLE IF NOT EXISTS online_pending(uid TEXT PRIMARY KEY, score INTEGER, attempts INTEGER DEFAULT 0)")
	sql("PRAGMA user_version=2")
	return commit()

func set_pref(key: String, value) -> void:
	prefs[key] = value
	config.set_value("settings",key,value)
	config.set_value("settings","schema",1)
	var tmp := path+".tmp"
	if config.save(tmp) != OK or DirAccess.rename_absolute(ProjectSettings.globalize_path(tmp),ProjectSettings.globalize_path(path)) != OK:
		broken = true

func sql(statement: String, args := []) -> Array:
	if broken:
		return []
	if not db.query_with_bindings(statement,args):
		push_error(db.error_message)
		broken = true
		return []
	return db.query_result

func row(statement: String, args := []) -> Dictionary:
	var rows := sql(statement,args)
	return {} if rows.is_empty() else rows[0]

func commit() -> bool:
	sql("COMMIT")
	if broken:
		db.query("ROLLBACK")
	return not broken

func stats() -> Dictionary:
	return row("SELECT * FROM totals WHERE slot=1")

func recent(before := {}, amount := 10) -> Array:
	if before.is_empty():
		return sql("SELECT * FROM runs ORDER BY ended DESC,id DESC LIMIT ?",[amount])
	return sql("SELECT * FROM runs WHERE (ended,id)<(?,?) ORDER BY ended DESC,id DESC LIMIT ?",[before.ended,before.id,amount])

func active() -> Dictionary:
	var item := row("SELECT * FROM active")
	if not item.is_empty():
		var snapshot = bytes_to_var(item.state)
		if not snapshot is Dictionary or snapshot.get("schema") != 1 or snapshot.get("id") != item.id or snapshot.get("generator") != 1:
			broken = true
			return {}
		item.state = snapshot
	return item

func save(route: Route, intent = null, replace := false) -> bool:
	sql("BEGIN IMMEDIATE")
	var existing := row("SELECT id FROM active")
	if (not replace and existing.get("id") != route.id) or not row("SELECT id FROM runs WHERE id=?",[route.id]).is_empty():
		db.query("ROLLBACK")
		return false
	sql("INSERT OR REPLACE INTO active VALUES(1,?,?,?)",[route.id,var_to_bytes(route.snapshot()),intent])
	if route.score > 0:
		sql("UPDATE totals SET taught=1 WHERE slot=1")
	return commit()

func finish(route: Route) -> bool:
	sql("BEGIN IMMEDIATE")
	if row("SELECT id FROM active").get("id") != route.id:
		db.query("ROLLBACK")
		return false
	var record := int(route.score > stats().get("best",0))
	var timestamp := int(Time.get_unix_time_from_system()*1000000)
	sql("INSERT INTO runs(id,ended,jumps,seconds,record) VALUES(?,?,?,?,?)",[route.id,timestamp,route.score,route.elapsed,record])
	sql("UPDATE totals SET best=max(best,?),games=games+1,jumps=jumps+?,seconds=seconds+? WHERE slot=1",[route.score,route.score,route.elapsed])
	sql("DELETE FROM active WHERE id=?",[route.id])
	return commit()

func close() -> void:
	db.close_db()
