part of '../t_pdf_reader.dart';

class PdfReaderState {
  bool isLoading = false;
  bool isError = false;
  String err = '';
  List<PageSize> originalPages = [];
  List<PageSize> pages = [];
  bool scrollDragging = false;
  double zoom = 0.7;
  double screenHeight = 0;
  double screenWidth = 0;
}

class PageState {
  List<PageSize> originalPages = [];
}
