return {
    enabled = true,
    activationRadius = 160,
    capacity = 8,
    reportChance = 0.08,
    declineChance = 0.15,
    buyerCooldown = 30,
    supplier = Vector3.new(-451, 0.3, 126),
    buyerRoute = {Vector3.new(-480, 0.3, 133), Vector3.new(-480, 0.3, 144)},
    order = {"neon", "sealed"},
    goods = {
        neon = {label = "Neonowy moduł", detail = "Fikcyjna elektronika bez miejskiej plomby.", cost = 130, value = 210, maximum = 5, reputation = 0},
        sealed = {label = "Zapieczętowany katalog", detail = "Fikcyjne archiwum hologramów spoza obiegu.", cost = 250, value = 400, maximum = 3, reputation = 3},
    },
}
