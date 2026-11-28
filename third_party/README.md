# third_party

Pacchetti vendorizzati dal fork upstream, fissati ai commit usati dall'app.
Le `.git` originali sono state rimosse: il codice è parte del repository per
garantire build riproducibili e evitare dipendenze da repository esterni.

| Pacchetto | Sorgente | Commit | Licenza |
|---|---|---|---|
| `matrix_gesture_detector` | https://github.com/lolocomotive/matrix_gesture_detector | `62749b7e18f6a61834ca7f5bb45f9c7ace12bdd2` | vedi `LICENSE` |
| `extended_image` | https://github.com/lolocomotive/extended_image | `9a0a7a577c29519d3535b14db95922bb0d53b78c` | vedi `LICENSE` |
| `flutter_image_editor/image_editor` | https://github.com/lolocomotive/flutter_image_editor | `e848b10f7be0e78dc89b0907b92859b66a12144e` | vedi `image_editor/LICENSE` |
| `whatsapp_stickers_plus` | https://github.com/lolocomotive/whatsapp_stickers_plus | `c435f986166c5734b1d64561307cad619814f531` | vedi `LICENSE` |
| `flutter_archive` | https://github.com/lolocomotive/flutter_archive | `555a589a0b4def2641f02e5352f4b842ccf9164d` | vedi `LICENSE` |

## Patch locali

- SDK constraint aggiornato a `<4.0.0` per compatibilità con Dart 3.14:
  `whatsapp_stickers_plus`, `flutter_image_editor/image_editor`,
  `image_editor_common`, `image_editor_platform_interface`.
- `image_editor` e `image_editor_common` ora usano `path:` verso i pacchetti
  locali (`image_editor_common`, `image_editor_platform_interface`) invece dei
  git URL, per evitare dipendenze di rete e versioni mobili.

Queste patch sono minime e vanno mantenute in caso di aggiornamento upstream.
