extends SceneTree

# The parent kills this isolated process only after the production journal
# has been committed and an unrelated transaction has been left open.
func _initialize():
	var args := OS.get_cmdline_user_args()
	var store := Archive.new()
	if not store.open("user://"+args[0]):
		quit(1)
		return
	var game := Session.new(store)
	if args[1]=="write":
		game.begin(2.0)
		game.press(1,0)
		game.release(1,125)
		store.sql("BEGIN IMMEDIATE")
		store.sql("DELETE FROM active")
		print("JOURNAL_READY")
		return
	var item := store.active()
	if item.is_empty() or item.intent==null:
		quit(2)
		return
	game.resume(item,2.0)
	if game.phase!=Session.Phase.OVER or not store.active().is_empty() or store.stats().games!=1 or store.finish(game.route):
		quit(3)
		return
	store.close()
	print("CRASH_RECOVERY_OK")
	quit()
