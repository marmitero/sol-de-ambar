extends RefCounted
const Catalog=preload("res://catalog.gd")
var stock=Catalog.ITEMS.duplicate()
func craft(index):
 var cost=Catalog.RECIPES[index]
 for key in cost:
  if stock[key]<cost[key]:return false
 for key in cost:stock[key]-=cost[key]
 stock[["pots","tonic"][index]]+=1
 return true
func pay(cost):
 if cost<0 or stock.gold<cost:return false
 stock.gold-=cost
 return true
func gather(kind):
 stock[Catalog.RESOURCES[kind]]+=1
