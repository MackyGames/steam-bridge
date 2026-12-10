# steam-bridge — Architecture Plan

Bridge and integration layer with Steam to run the user's Steam games natively on macOS (Apple Silicon), preserving legitimate license verification.

---

## 🎯 Goal
Let native or recompiled games talk to the Steam client for macOS through their AppID, validating account ownership without requiring heavy emulators or breaking DRM mechanisms.

---

## 🔬 Research and Open-Source References

* **[NotProton (`NotProtonNot/NotProton`)](https://github.com/NotProtonNot/NotProton):**
  * Enables native **Steam Play** functionality in the Steam client for macOS.
  * **Key components to study/reuse:**
    * `lsteamclient`: macOS port of Valve's wrapper that connects Windows calls with the real client.
    * `steam-shim`: port of Proton 9.0's `steam-helper` to coordinate game launch with the Steam client.
* **Related projects in the ecosystem:**
  * `natbro/kaon` (Kaon by Nat Brown).
  * `mont127/Neutron` (Neutron by mont127).

---

## 💡 Design Principle (Bridge Pattern)
1. The recompiled game requests the Steam API (`steam_api64.dll` or `steam_api.dll`).
2. The shim intercepts the call and forwards it to Valve's official macOS library (`libsteam_api.dylib`) or through `lsteamclient`.
3. The Steam client authenticated on macOS validates that the user really owns the game in their library.

---

## 🎮 Games that use it
* `aomretold-mac` (*Age of Mythology: Retold*, Steam)
* `sims2-mac` (*The Sims 2 Legacy Collection*, Steam — `steam_api.dll`)
