## 1. Проект Godot

- [x] 1.1 Создать `project.godot`: Godot 4, имя `Abandoned Lab`, `Forward Plus`, `rendering/renderer/rendering_method="forward_plus"`, тёмный цвет очистки, окно около 1280×720, `run/main_scene` на `res://scenes/main.tscn`
- [x] 1.2 Добавить действия `move_forward` (W), `move_back` (S), `move_left` (A), `move_right` (D), `interact` (E), `sprint` (Shift), `crouch` (Ctrl), `flashlight` (F) с `physical_keycode`. Escape оставить на встроенном `ui_cancel`

## 2. Игрок

- [x] 2.1 Собрать `scenes/player/player.tscn`: `CharacterBody3D`, капсула, `Head`, `Camera3D`, `SpotLight3D` (выключен, без теней), `RayCast3D` на слой интерактива, проверка пространства над головой
- [x] 2.2 В `player.gd` реализовать гравитацию, ходьбу относительно рысканья, удержание спринта и приседа (присед перебивает спринт и опускает голову и капсулу), захват мыши, лимит тангажа, освобождение по `ui_cancel` и повторный захват кликом
- [x] 2.3 Переключать фонарик по F и добавить покачивание `Head` только при движении по полу, с большей амплитудой в спринте и меньшей в приседе

## 3. Серая комната

- [x] 3.1 Собрать `scenes/main.tscn`: `WorldEnvironment` (тёмная ночь, экспоненциальный туман около плотности 0.04, `ssao_enabled`), слабый `DirectionalLight3D` без теней
- [x] 3.2 Добавить пол (`PlaneMesh` плюс толстый `BoxShape3D`) и четыре стены (`BoxMesh` и `BoxShape3D`) из серого `StandardMaterial3D`, без потолка, моделей и врагов
- [x] 3.3 Поставить инстанс игрока внутри комнаты на полу и назначить сцену главной

## 4. Взаимодействие и HUD

- [x] 4.1 Написать `scripts/interactable.gd` с `class_name Interactable` и пустым `interact`
- [x] 4.2 Собрать `scenes/ui/hud.tscn`: точка-прицел по центру и скрытая метка «Нажми E»; `show_prompt(show: bool)` только меняет видимость метки. Игрок инстансирует HUD
- [x] 4.3 В `player.gd` каждый физический кадр искать `Interactable` по предкам коллайдера луча, показывать подсказку и по E вызывать `interact` только если цель есть
- [x] 4.4 Собрать `scenes/props/test_box.tscn`: серый `StaticBody3D` на слое интерактива, скрипт расширяет `Interactable` и переключает albedo. Поставить один ящик в комнате перед игроком
