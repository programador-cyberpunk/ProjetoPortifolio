import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:image_collage_widget/image_collage_widget.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:screenshot/screnshoot.dart';
import 'package:open_file_plus/open_file_plus.dart';
import 'package:persmission_handler/permission_handler.dart';

class HomeScreen extends Stateful Widget{
    const HomeScreen({super.key});

   @override
   State<HomeScreen> createState() =>_HomeScreenState(); 
}

class _HomeScreenState extends State<HomeScreen>{
    final _screenshotController = _screenshotController();
    final _imagePicker = ImagePicker();
    final List<File> _images = [];
    bool _isLoading = false;

// pedindo permissao para tirar foto
Future<void> _takePhoto() async{
    var status = await Permission.camera.request();
     if(status.isGranted){
        final XFile? pickedFile = await _imagePicker.pickImage(source: ImageSource.camera);

    if(pickedFile != null){
        setState((){
            _images.add(File(pickedFile.path));
        });
    }else{
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('A permissão de acesso a camera é necessaria para o uso do aplicativo'));
        );
    }
     }
}

//funcao para pegar e salvar a imagem em pdf
Future<void> _saveAsPdf() async{
    setState((){
        _isLoading = true;
    });
  try{
    final imageBytes = await _screenshotController.capture();
     if(imageBytes == null) return;

     final pdf = pw.Document();
     final image = pw.MemoryImage(imageBytes);

     pdf.addPage(pw.Page(
        build: (pw.Context context){
            return pw.Center(child: pw.Image(image));
        },
     ));

     final outputDir = await getApplicationDocumentDirectory();
     final outputFile = File('${outputDir.path}/mosaico.pdf');
     await outputFile.writeAsBytes(await pdf.save());

     ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erro ao salvar PDF: $e')),
     );
  } finally {
    setState((){
        _isLoading = false;
    });
  }
}
@override
Widget build(BuildContext context){
    return Scaffold(
        appBar: AppBar(
            title: const Text('Gerador de Mosaico em PDF'),
            backgroundColor: Colors.blueGrey,
        ),
        body: Column(
            children: [
                Expanded(
                    child: Screenshot(
                        controller: _screenshotController,
                        child: Container(
                            color: Colors.white,
                            child: _images.isEmpty
                            ? const Center(child: Text('Vamos começar?tire a primeira foto'))
                            : ImageCollageWidget(
                                collageType: CollageType.auto,
                                images: _images.map((file) => Image.file(file)).toList(),
                            ),
                        ),
                    ),
                  if(_isLoading)
                  const Padding(
                    padding: EdgeInsets.all(16.0),
                    child: CircularProgressIndicator(),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children:[
                            ElevatedButton.icon(
                                icon: const Icon(Icons.camera_alt),
                                label: const Text('Tirar Foto'),
                                onPressed: _takePhoto,
                                style: ElevatedButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12)
                                ),
                            ),
                            ElevatedButton.icon(
                                icon: const Icon(Icons.picture_as_pdf),
                                label: const Text('Salvar em PDF'),
                                onPressed: _images.isEmpty || _isLoading ? null : _saveAsPdf,
                                style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.green,
                                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12)
                                ),
                            ),
                        ],
                    ),
                  )
                ),
            ],
        );
    )
}
}

