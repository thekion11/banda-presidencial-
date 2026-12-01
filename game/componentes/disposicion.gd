class_name Disposicion
extends RefCounted
## Formato de la interfaz: vertical (teléfono, el diseño de la maqueta) u horizontal (ventana ancha de escritorio).
## En Android es SIEMPRE vertical. La versión horizontal solo existe en el escritorio de Windows (ampliación del
## 1-dic-2026, `docs/DECISIONES.md` §CF) y se activa cuando la ventana es al menos un 20 % más ancha que alta.
## Las pruebas fuerzan `escritorio` para ejercitar los dos formatos sin depender del sistema operativo.

const BASE := Vector2i(1280, 720)  # lienzo lógico del formato horizontal (se expande si la ventana es más ancha o más alta)
const UMBRAL := 1.2  # relación ancho/alto desde la que la ventana se considera horizontal
const MINIMO_VENTANA := Vector2i(360, 480)  # ventana mínima del escritorio (más angosta que alta, vuelve al formato vertical)

static var escritorio: bool = OS.get_name() == "Windows"


## ¿Esta ventana usa el formato horizontal? (solo en escritorio y con la ventana más ancha que alta).
static func horizontal(ventana: Vector2i) -> bool:
	return escritorio and ventana.x > 0 and ventana.y > 0 and float(ventana.x) / float(ventana.y) >= UMBRAL


## ¿La ventana actual usa el formato horizontal? Para las pantallas que se arman según el formato.
static func activa() -> bool:
	var arbol := Engine.get_main_loop() as SceneTree
	return arbol != null and horizontal(arbol.root.size)
