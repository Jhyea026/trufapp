import 'package:flutter/widgets.dart';

import 'topo_seguro_stub.dart'
    if (dart.library.js_interop) 'topo_seguro_web.dart';

/// Altura da barra do relógio/bateria no iPhone (PWA instalado).
///
/// Com a barra transparente (`black-translucent` no index.html) o app
/// desenha atrás dela, mas o Flutter na web informa altura 0. Este widget
/// mede a altura de verdade no navegador e passa para o app inteiro: assim
/// AppBar, SafeArea etc. descem o conteúdo e pintam a cor da tela atrás do
/// relógio (a faixa muda de cor conforme a tela aberta).
///
/// Uso (uma vez só, no GetMaterialApp):
///   builder: (context, child) => TopoSeguro(child: child!),
class TopoSeguro extends StatelessWidget {
  const TopoSeguro({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    if (mq.padding.top > 0) return child; // o Flutter já informou

    final topo = alturaTopoSeguro();
    if (topo <= 0) return child; // computador, Android, navegador comum

    return MediaQuery(
      data: mq.copyWith(
        padding: mq.padding.copyWith(top: topo),
        viewPadding: mq.viewPadding.copyWith(top: topo),
      ),
      child: child,
    );
  }
}
