extends RefCounted
static func life(progress,mastery):
 return 100+15*(progress.lv-1)+mastery*10+(20 if progress.vault==2 else 0)
static func attack(progress,mastery):
 return 13+progress.lv*3+mastery*5
static func cooldown(boots):
 return 3.0 if boots else 5.0
