# steam-bridge — Plan de Arquitectura

Capa de puente e integración con Steam para ejecutar juegos de Steam del usuario de forma nativa en macOS (Apple Silicon), preservando la verificación legítima de licencias.

---

## 🎯 Objetivo
Permitir que juegos nativos o recompilados se comuniquen con el cliente de Steam para macOS mediante su AppID, validando la propiedad de la cuenta sin requerir emuladores pesados ni violar mecanismos de DRM.

---

## 🔬 Referencias de Investigación y Código Abierto

* **[NotProton (`NotProtonNot/NotProton`)](https://github.com/NotProtonNot/NotProton):**
  * Habilita la funcionalidad nativa de **Steam Play** en el cliente de Steam para macOS.
  * **Componentes clave a estudiar/reutilizar:**
    * `lsteamclient`: Port a macOS del wrapper de Valve para comunicar llamadas de Windows con el cliente real.
    * `steam-shim`: Port de `steam-helper` de Proton 9.0 para coordinar el arranque de juegos con el cliente de Steam.
* **Proyectos afines del ecosistema:**
  * `natbro/kaon` (Kaon de Nat Brown).
  * `mont127/Neutron` (Neutron de mont127).

---

## 💡 Principio de Diseño (Bridge Pattern)
1. El juego recompilado solicita la API de Steam (`steam_api64.dll` o `steam_api.dll`).
2. El shim intercepta la llamada y la reenvía a la librería oficial de macOS de Valve (`libsteam_api.dylib`) o a través de `lsteamclient`.
3. El cliente de Steam autenticado en macOS valida que el usuario realmente es el dueño del juego en su biblioteca.

---

## 🎮 Juegos que lo usan
* `aomretold-mac` (*Age of Mythology: Retold*, Steam)
* `sims2-mac` (*The Sims 2 Legacy Collection*, Steam — `steam_api.dll`)
