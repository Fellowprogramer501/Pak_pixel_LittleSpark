class_name PuzzleDefs
extends RefCounted
## Puzzle data. Grid tokens: <type><rotation 0-3>. Types: S source (opens E at rot 0, fixed),
## G goal (opens N at rot 0, fixed), L straight, C corner, T tee, X cross, ".." blocked.
## "path": the intended route as [col,row,rot] - used only by the hint.

static func get_def(id: String) -> Dictionary:
    match id:
        "lamp":
            return {
                "title": "The Lamp Circuit",
                "subtitle": "Turn the pieces so the spark can travel from IN to OUT.",
                "grid": ["S0 L0 C0", "C0 T2 L1", "L0 C1 G0"],
                "path": [[1, 0, 1], [2, 0, 2], [2, 1, 0]],
            }
        "fridge":
            return {
                "title": "The Fridge Line",
                "subtitle": "Some squares are dead. Find the route around them.",
                "grid": ["S0 L0 C0 ..", "L0 X0 C2 C0", ".. T0 .. L1", ".. C0 L0 G0"],
                "path": [[1, 0, 1], [2, 0, 2], [2, 1, 0], [3, 1, 2], [3, 2, 0]],
            }
        "street":
            return {
                "title": "The Streetlight Line",
                "subtitle": "A longer route, with dead squares in the way.",
                "grid": ["S0 L0 C0 .. ..", ".. X0 L1 .. C1", "L0 .. C2 L0 C0", ".. T1 .. C0 G0"],
                "path": [[1, 0, 1], [2, 0, 2], [2, 1, 0], [2, 2, 0], [3, 2, 1], [4, 2, 2]],
            }
        "store":
            return {
                "title": "The Cooler Line",
                "subtitle": "The shop's cooler is dead. Wake it up.",
                "grid": ["S0 C0 X0 ..", ".. L1 T1 C0", "C2 C3 L0 G3"],
                "path": [[1, 0, 2], [1, 1, 0], [1, 2, 0], [2, 2, 1]],
            }
    return {}
