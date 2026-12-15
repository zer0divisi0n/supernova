# Third-party notices

## NovaMac

Supernova is modelled on [NovaMac](https://github.com/maneak07/NovaMac). The
protocol knowledge taken from it (the black screen, test pattern and freeze
registers, the sequence that ends a test pattern, the hardware ID register,
and the tables that map family and hardware IDs to models and Outputs) is
marked "NovaMac" in `packages/core/lib/src/registers.dart`,
`packages/core/lib/src/catalog.dart` and
`packages/core/lib/src/controller_model.dart`.

```
MIT License

Copyright (c) 2026 Mikhail Nosachev

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
```

## Dependencies

The licenses of the Dart and Flutter packages are shown in the app under
Settings → Licenses.

libserialport (LGPL-3.0) is not used yet. Check its terms before USB serial
is packaged (#4, #28).
