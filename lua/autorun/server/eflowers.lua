EFlowers = EFlowers or {
    CVars = {
        GiftCooldown = CreateConVar("eflowers_gift_cooldown", "60", FCVAR_ARCHIVE, "[EFlowers]: КД на передаривание цветов (0 - отключено)", 0, 3600),
        NeedView = CreateConVar("eflowers_gift_need_view", "1", FCVAR_ARCHIVE, "[EFlowers]: Для дарения цветов нужно, чтобы игрок смотрел на дарящего? (0 - нет, 1 - да)", 0, 1)
    }
}