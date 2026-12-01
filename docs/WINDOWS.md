# Versión para Windows

Segunda plataforma del juego (ampliación autorizada el 1-dic-2026, `docs/DECISIONES.md` §CE). Android sigue siendo la plataforma principal y la referencia de rendimiento y de la maqueta (U1). La ventana de escritorio abre con proporciones de teléfono (450×974) y se puede redimensionar.

## Qué se genera
Cada ejecución del flujo **Windows (instalador y portable)** deja el artefacto `presidente-windows` con:
| Archivo | Para qué |
|---|---|
| `Presidente-de-Chile-Setup-<versión>.exe` | Instalador en español: instala sin permisos de administrador (o para todos los usuarios si se elige), accesos directos, desinstalador en «Aplicaciones» |
| `Presidente-de-Chile-<versión>-portable.zip` | El `.exe` solo, sin instalar |
| `SHA256SUMS.txt` | Sumas de verificación para comprobar la descarga |

El `.exe` lleva icono, versión, descripción y copyright en sus Propiedades, y los datos del juego adentro.

## Cómo obtenerlo
GitHub → **Actions** → «Windows (instalador y portable)» → **Run workflow** (o se genera solo con cada cambio relevante en `main`) → abre la ejecución y baja el artefacto.

## Para que sea realmente «oficial»: firma de código
Sin firma, Windows SmartScreen muestra «Windows protegió su PC / editor desconocido». Es normal y no es un virus, pero no es un lanzamiento oficial. Opciones:
1. **Certificado de firma de código** (OV o EV) de una autoridad certificadora; los EV evitan SmartScreen de inmediato y los OV lo hacen con reputación. Costo anual del orden de cientos de dólares (verificar precios vigentes).
2. **Microsoft Store**: se publica un paquete firmado por Microsoft y no hay aviso de SmartScreen; requiere cuenta de desarrollador (pago único, de unos 19 USD para personas; verificar) y empaquetar como MSIX (no incluido aún).
3. **Servicios de firma administrados** (p. ej. Azure Trusted Signing): su disponibilidad depende del país y del tipo de cuenta; verificar para Chile.

Con un certificado `.pfx`, solo hay que crear dos secretos en GitHub (Settings → Secrets and variables → Actions): `WINDOWS_CERT_PFX_BASE64` (el .pfx en base64) y `WINDOWS_CERT_PASSWORD`. El flujo firma el `.exe` y el instalador y lo verifica. No se ha probado con un certificado real: la primera vez revisa el registro del paso «Firma de código».

## Antes de publicarlo
- Cambiar el nombre del editor («Presidente de Chile» hoy) en `export_presets.cfg` (`company_name`, `copyright`) y `tools/windows/presidente.iss` (`AppPublisher`) por el real.
- Medir rendimiento en un PC real y revisar la política de privacidad y el aviso de ficción satírica (`docs/POLITICA_PRIVACIDAD.md`, `docs/COMPLIANCE_CHILE_ONU.md`), que aplican igual.
- Probar el instalador en un Windows limpio (instalar, abrir, desinstalar). Lo único verificado hasta ahora es que el CI compila y empaqueta.

## Compilarlo en tu PC
Con Godot 4.7.2 y sus plantillas de exportación, y rcedit configurado en Editor Settings (`export/windows/rcedit`):
```
godot --headless --import --path .
godot --headless --path . --export-release "Windows" build/windows/presidente-de-chile.exe
```
Para el instalador: Inno Setup 6 y `ISCC /DAppVersion=<versión> tools\windows\presidente.iss`.
