extends Resource

const Item := preload("item.gd")

class Loot:
	var coins := 0
	var item: Item

@export var items: Array[Resource] = []
@export var weights: Array[float] = []
@export var empty_weight := 5.0
@export var min_coins := 1
@export var max_coins := 5
@export_range(0.0, 1.0) var spider_chance := 0.05

func pick(rng: RandomNumberGenerator) -> Loot:
	var loot := Loot.new()
	loot.coins = rng.randi_range(min_coins, max_coins)
	var all: Array[float] = weights.duplicate()
	all.append(empty_weight)
	var total := 0.0
	for weight in all:
		total += weight
	var target := rng.randf() * total
	for i in items.size():
		target -= all[i]
		if target < 0.0:
			loot.item = items[i] as Item
			break
	return loot
