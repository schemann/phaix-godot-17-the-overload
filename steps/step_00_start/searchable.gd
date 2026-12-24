extends Area3D

const Inventory := preload("inventory.gd")
const Item := preload("item.gd")
const LootTable := preload("loot_table.gd")
const Seeds := preload("seeds.gd")
const CoinScene := preload("coin.tscn")
const TABLE: LootTable = preload("loot_table.tres")

signal opened

const OPEN_TIME := 0.4
const SHOW_TIME := 0.8
const ITEM_OFFSET := Vector3(0.27, 0.0, 0.0)

@export var mover: Node3D
@export var contents: Node3D
@export var skitter: Node3D
@export var slide := Vector3.ZERO
@export var swing := 0.0

var chain_seed := 0
var loot_id := 0
var is_open := false
var shown := false
var has_spider := false
var coins := 0
var item: Item
var coin_models: Array[Node3D] = []
var item_model: Node3D

@onready var view: Marker3D = $View

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

func _on_body_entered(body: Node3D) -> void:
	var searcher := body.get_node_or_null("Searcher")
	if searcher != null:
		searcher.came_near(self)

func _on_body_exited(body: Node3D) -> void:
	var searcher := body.get_node_or_null("Searcher")
	if searcher != null:
		searcher.went_away(self)

func open() -> void:
	if is_open:
		return
	is_open = true
	var rng := RandomNumberGenerator.new()
	rng.seed = Seeds.child(chain_seed, "loot", loot_id)
	var loot := TABLE.pick(rng)
	var spider_rng := RandomNumberGenerator.new()
	spider_rng.seed = Seeds.child(chain_seed, "skitter", loot_id)
	has_spider = skitter != null and spider_rng.randf() < TABLE.spider_chance
	if has_spider:
		skitter.visible = true
	else:
		coins = loot.coins
		item = loot.item
		for i in coins:
			var coin := CoinScene.instantiate() as Node3D
			coin.position = Vector3((i % 3 - 1) * 0.1, 0.0, (floori(i / 3.0) - 0.5) * 0.1)
			coin.rotation.y = i * 1.3
			contents.add_child(coin)
			coin_models.append(coin)
		if item != null:
			item_model = item.model.instantiate() as Node3D
			item_model.position = ITEM_OFFSET
			contents.add_child(item_model)
	var tween := create_tween().set_parallel().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tween.tween_property(mover, "position", mover.position + slide, OPEN_TIME)
	tween.tween_property(mover, "rotation_degrees:y", mover.rotation_degrees.y + swing, OPEN_TIME)
	tween.chain().tween_callback(_show).set_delay(SHOW_TIME)

func _show() -> void:
	shown = true
	opened.emit()

func take(inventory: Inventory) -> bool:
	var took := coins > 0
	inventory.add_coins(coins)
	coins = 0
	for coin in coin_models:
		coin.queue_free()
	coin_models.clear()
	if item != null and inventory.add(item):
		item = null
		item_model.queue_free()
		took = true
	return took
