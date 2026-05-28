import Foundation
import SwiftData

struct SeedData {

    static func populateIfEmpty(context: ModelContext) {
        let descriptor = FetchDescriptor<Dish>()
        let count = (try? context.fetchCount(descriptor)) ?? 0
        guard count == 0 else { return }

        let dishes = createDishes()
        for dish in dishes {
            context.insert(dish)
        }

        let templates = createTemplates(dishes: dishes)
        for template in templates {
            context.insert(template)
        }

        try? context.save()
    }

    private static func createDishes() -> [Dish] {
        var all: [Dish] = []

        // MARK: - Carne
        all.append(makeDish("Pollo al horno con limón", cat: .carne, notes: "200°C, 45 min", ingredients: [
            ("Pollo entero", 1.5, "kg", .carnes),
            ("Limón", 2, "unidades", .frutas),
            ("Ajo", 4, "dientes", .verduras),
            ("Aceite de oliva", 3, "cucharadas", .condimentos),
            ("Romero", 1, "cucharadita", .condimentos),
            ("Patata", 4, "unidades", .verduras),
        ]))

        all.append(makeDish("Filetes de ternera con pimientos", cat: .carne, notes: "A la plancha, 3 min por lado", ingredients: [
            ("Filete de ternera", 500, "g", .carnes),
            ("Pimiento rojo", 2, "unidades", .verduras),
            ("Pimiento verde", 1, "unidades", .verduras),
            ("Aceite de oliva", 2, "cucharadas", .condimentos),
            ("Sal", 1, "cucharadita", .condimentos),
        ]))

        all.append(makeDish("Albóndigas en salsa", cat: .carne, notes: "Cocer 20 min a fuego lento", ingredients: [
            ("Carne picada", 400, "g", .carnes),
            ("Cebolla", 1, "unidades", .verduras),
            ("Tomate triturado", 400, "g", .verduras),
            ("Pan rallado", 50, "g", .cereales),
            ("Huevo", 1, "unidades", .otros),
            ("Ajo", 2, "dientes", .verduras),
        ]))

        all.append(makeDish("Pollo a la plancha", cat: .carne, notes: "Con ensalada verde", ingredients: [
            ("Pechuga de pollo", 400, "g", .carnes),
            ("Aceite de oliva", 1, "cucharadas", .condimentos),
            ("Sal", 1, "cucharadita", .condimentos),
            ("Pimienta", 1, "cucharadita", .condimentos),
        ]))

        // MARK: - Pescado
        all.append(makeDish("Salmón al horno con verduras", cat: .pescado, notes: "180°C, 20 min", ingredients: [
            ("Salmón", 400, "g", .pescados),
            ("Calabacín", 1, "unidades", .verduras),
            ("Zanahoria", 2, "unidades", .verduras),
            ("Aceite de oliva", 2, "cucharadas", .condimentos),
            ("Limón", 1, "unidades", .frutas),
        ]))

        all.append(makeDish("Merluza a la plancha", cat: .pescado, notes: "Con limón y perejil", ingredients: [
            ("Merluza", 400, "g", .pescados),
            ("Limón", 1, "unidades", .frutas),
            ("Perejil", 1, "cucharadita", .condimentos),
            ("Aceite de oliva", 1, "cucharadas", .condimentos),
        ]))

        all.append(makeDish("Atún con tomate", cat: .pescado, ingredients: [
            ("Atún fresco", 400, "g", .pescados),
            ("Tomate triturado", 300, "g", .verduras),
            ("Cebolla", 1, "unidades", .verduras),
            ("Pimiento verde", 1, "unidades", .verduras),
            ("Aceite de oliva", 2, "cucharadas", .condimentos),
        ]))

        // MARK: - Pasta
        all.append(makeDish("Espaguetis a la boloñesa", cat: .pasta, notes: "Salsa casera, 30 min", ingredients: [
            ("Espaguetis", 400, "g", .cereales),
            ("Carne picada", 300, "g", .carnes),
            ("Tomate triturado", 400, "g", .verduras),
            ("Cebolla", 1, "unidades", .verduras),
            ("Zanahoria", 1, "unidades", .verduras),
            ("Aceite de oliva", 2, "cucharadas", .condimentos),
        ]))

        all.append(makeDish("Macarrones con queso", cat: .pasta, ingredients: [
            ("Macarrones", 400, "g", .cereales),
            ("Queso rallado", 150, "g", .lacteos),
            ("Leche", 200, "ml", .lacteos),
            ("Mantequilla", 30, "g", .lacteos),
            ("Nuez moscada", 1, "cucharadita", .condimentos),
        ]))

        all.append(makeDish("Pasta al pesto", cat: .pasta, notes: "Pesto casero o comprado", ingredients: [
            ("Pasta corta", 400, "g", .cereales),
            ("Pesto", 100, "g", .condimentos),
            ("Parmesano", 50, "g", .lacteos),
            ("Piñones", 30, "g", .otros),
        ]))

        // MARK: - Legumbres
        all.append(makeDish("Lentejas estofadas", cat: .legumbres, notes: "Con chorizo y verduras, 45 min", ingredients: [
            ("Lentejas", 400, "g", .cereales),
            ("Chorizo", 100, "g", .carnes),
            ("Patata", 2, "unidades", .verduras),
            ("Zanahoria", 2, "unidades", .verduras),
            ("Cebolla", 1, "unidades", .verduras),
            ("Pimentón", 1, "cucharadita", .condimentos),
        ]))

        all.append(makeDish("Garbanzos con espinacas", cat: .legumbres, ingredients: [
            ("Garbanzos cocidos", 400, "g", .cereales),
            ("Espinacas", 200, "g", .verduras),
            ("Ajo", 3, "dientes", .verduras),
            ("Comino", 1, "cucharadita", .condimentos),
            ("Pimentón", 1, "cucharadita", .condimentos),
        ]))

        all.append(makeDish("Alubias con verduras", cat: .legumbres, ingredients: [
            ("Alubias blancas cocidas", 400, "g", .cereales),
            ("Pimiento rojo", 1, "unidades", .verduras),
            ("Calabacín", 1, "unidades", .verduras),
            ("Tomate triturado", 200, "g", .verduras),
            ("Cebolla", 1, "unidades", .verduras),
        ]))

        // MARK: - Sopa / Crema
        all.append(makeDish("Crema de calabaza", cat: .sopa, notes: "Con un toque de jengibre", ingredients: [
            ("Calabaza", 500, "g", .verduras),
            ("Cebolla", 1, "unidades", .verduras),
            ("Nata", 100, "ml", .lacteos),
            ("Jengibre", 1, "cucharadita", .condimentos),
            ("Caldo de verduras", 500, "ml", .otros),
        ]))

        all.append(makeDish("Sopa de pollo", cat: .sopa, ingredients: [
            ("Pechuga de pollo", 200, "g", .carnes),
            ("Fideos", 100, "g", .cereales),
            ("Zanahoria", 2, "unidades", .verduras),
            ("Caldo de pollo", 1, "L", .otros),
            ("Perejil", 1, "cucharadita", .condimentos),
        ]))

        // MARK: - Ensalada
        all.append(makeDish("Ensalada César", cat: .ensalada, ingredients: [
            ("Lechuga romana", 1, "unidades", .verduras),
            ("Pechuga de pollo", 200, "g", .carnes),
            ("Parmesano", 50, "g", .lacteos),
            ("Pan tostado", 50, "g", .cereales),
            ("Salsa César", 3, "cucharadas", .condimentos),
        ]))

        all.append(makeDish("Ensalada mixta", cat: .ensalada, ingredients: [
            ("Lechuga", 1, "unidades", .verduras),
            ("Tomate", 2, "unidades", .verduras),
            ("Atún en lata", 1, "unidades", .pescados),
            ("Huevo cocido", 2, "unidades", .otros),
            ("Aceitunas", 50, "g", .verduras),
            ("Aceite de oliva", 2, "cucharadas", .condimentos),
        ]))

        // MARK: - Desayuno
        all.append(makeDish("Tostadas con tomate", cat: .desayuno, ingredients: [
            ("Pan de hogaza", 4, "rebanadas", .cereales),
            ("Tomate", 2, "unidades", .verduras),
            ("Aceite de oliva", 2, "cucharadas", .condimentos),
            ("Sal", 1, "cucharadita", .condimentos),
        ]))

        all.append(makeDish("Yogur con fruta y granola", cat: .desayuno, ingredients: [
            ("Yogur natural", 2, "unidades", .lacteos),
            ("Plátano", 1, "unidades", .frutas),
            ("Fresas", 100, "g", .frutas),
            ("Granola", 60, "g", .cereales),
        ]))

        // MARK: - Postre
        all.append(makeDish("Fruta de temporada", cat: .postre, ingredients: [
            ("Manzana", 2, "unidades", .frutas),
            ("Naranja", 2, "unidades", .frutas),
            ("Plátano", 2, "unidades", .frutas),
        ]))

        all.append(makeDish("Natillas caseras", cat: .postre, notes: "Receta de la abuela", ingredients: [
            ("Leche", 500, "ml", .lacteos),
            ("Huevo", 3, "unidades", .otros),
            ("Azúcar", 100, "g", .otros),
            ("Canela en rama", 1, "unidades", .condimentos),
            ("Corteza de limón", 1, "unidades", .frutas),
        ]))

        return all
    }

    private static func makeDish(_ name: String, cat: DishCategory, notes: String = "", ingredients: [(String, Double, String, IngredientCategory)]) -> Dish {
        let dish = Dish(name: name, notes: notes, category: cat)
        for (iName, qty, unit, iCat) in ingredients {
            dish.ingredients.append(Ingredient(name: iName, quantity: qty, unit: unit, category: iCat))
        }
        return dish
    }

    private static func createTemplates(dishes: [Dish]) -> [MenuTemplate] {
        func find(_ name: String) -> Dish? {
            dishes.first { $0.name == name }
        }

        // Menú semanal equilibrado
        let template1 = MenuTemplate(name: "Menú equilibrado")
        let slots1: [(DayOfWeek, MealType, String)] = [
            (.lunes, .desayuno, "Tostadas con tomate"),
            (.lunes, .comida, "Lentejas estofadas"),
            (.lunes, .cena, "Ensalada mixta"),
            (.martes, .desayuno, "Yogur con fruta y granola"),
            (.martes, .comida, "Pollo al horno con limón"),
            (.martes, .cena, "Crema de calabaza"),
            (.miercoles, .desayuno, "Tostadas con tomate"),
            (.miercoles, .comida, "Espaguetis a la boloñesa"),
            (.miercoles, .cena, "Merluza a la plancha"),
            (.jueves, .desayuno, "Yogur con fruta y granola"),
            (.jueves, .comida, "Garbanzos con espinacas"),
            (.jueves, .cena, "Ensalada César"),
            (.viernes, .desayuno, "Tostadas con tomate"),
            (.viernes, .comida, "Salmón al horno con verduras"),
            (.viernes, .cena, "Sopa de pollo"),
            (.sabado, .desayuno, "Yogur con fruta y granola"),
            (.sabado, .comida, "Filetes de ternera con pimientos"),
            (.sabado, .cena, "Pasta al pesto"),
            (.domingo, .desayuno, "Tostadas con tomate"),
            (.domingo, .comida, "Albóndigas en salsa"),
            (.domingo, .cena, "Macarrones con queso"),
        ]
        for (day, meal, dishName) in slots1 {
            let slot = MenuSlot(day: day, meal: meal, dish: find(dishName))
            slot.template = template1
            template1.slots.append(slot)
        }

        // Menú rápido
        let template2 = MenuTemplate(name: "Menú rápido entre semana")
        let slots2: [(DayOfWeek, MealType, String)] = [
            (.lunes, .comida, "Pasta al pesto"),
            (.lunes, .cena, "Ensalada mixta"),
            (.martes, .comida, "Pollo a la plancha"),
            (.martes, .cena, "Crema de calabaza"),
            (.miercoles, .comida, "Atún con tomate"),
            (.miercoles, .cena, "Alubias con verduras"),
            (.jueves, .comida, "Macarrones con queso"),
            (.jueves, .cena, "Ensalada César"),
            (.viernes, .comida, "Merluza a la plancha"),
            (.viernes, .cena, "Sopa de pollo"),
        ]
        for (day, meal, dishName) in slots2 {
            let slot = MenuSlot(day: day, meal: meal, dish: find(dishName))
            slot.template = template2
            template2.slots.append(slot)
        }

        return [template1, template2]
    }
}
