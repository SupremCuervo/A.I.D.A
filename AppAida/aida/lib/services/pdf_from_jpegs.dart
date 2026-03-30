import "dart:typed_data";

import "package:pdf/pdf.dart";
import "package:pdf/widgets.dart" as pw;

Future<Uint8List> jpegsAPdf(List<Uint8List> jpegs) async {
	final doc = pw.Document();
	for (final jpeg in jpegs) {
		final im = pw.MemoryImage(jpeg);
		doc.addPage(
			pw.Page(
				pageFormat: PdfPageFormat.a4,
				build: (ctx) => pw.Center(child: pw.Image(im, fit: pw.BoxFit.contain)),
			),
		);
	}
	return Uint8List.fromList(await doc.save());
}
