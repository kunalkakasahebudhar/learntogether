import 'package:flutter/material.dart';
import 'package:learntogether/models/notes_model.dart';
import 'package:file_picker/file_picker.dart';

class UploadNotesController {
  final TextEditingController titleController = TextEditingController();

  String? selectedSubject;
  List<String> tags = [];
  NotesVisibility selectedVisibility = NotesVisibility.public;
  String? selectedFilePath;
  String? selectedFileName;
  String? selectedFileType;
  int? selectedFileSize;
  bool isLoading = false;
  String? errorMessage;

  final List<String> availableSubjects = [
    'Flutter',
    'Web',
    'Math',
    'Python',
    'Physics',
    'Chemistry',
  ];

  final List<String> suggestedTags = [
    'beginner',
    'exam',
    'revision',
    'advanced',
    'tutorial',
  ];

  // Select file
  Future<void> selectFile() async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: [
          'pdf',
          'doc',
          'docx',
          'ppt',
          'pptx',
          'jpg',
          'jpeg',
          'png',
        ],
      );

      if (result != null) {
        selectedFilePath = result.files.single.path;
        selectedFileName = result.files.single.name;
        selectedFileType = result.files.single.extension ?? '';
        selectedFileSize = result.files.single.size;
      }
    } catch (e) {
      errorMessage = 'Failed to select file: ${e.toString()}';
    }
  }

  // Set subject
  void setSubject(String subject) {
    selectedSubject = subject;
  }

  // Add tag
  void addTag(String tag) {
    if (!tags.contains(tag) && tag.trim().isNotEmpty) {
      tags.add(tag.trim());
    }
  }

  // Remove tag
  void removeTag(String tag) {
    tags.remove(tag);
  }

  // Set visibility
  void setVisibility(NotesVisibility visibility) {
    selectedVisibility = visibility;
  }

  // Validate form
  bool validate() {
    if (titleController.text.trim().isEmpty) {
      errorMessage = 'Please enter notes title';
      return false;
    }
    if (selectedSubject == null || selectedSubject!.isEmpty) {
      errorMessage = 'Please select a subject';
      return false;
    }
    if (selectedFilePath == null) {
      errorMessage = 'Please select a file';
      return false;
    }
    return true;
  }

  // Upload notes
  Future<NotesModel?> uploadNotes() async {
    if (!validate()) {
      return null;
    }

    isLoading = true;
    errorMessage = null;

    try {
      // TODO: Call API to upload notes
      await Future.delayed(const Duration(seconds: 2));

      final notes = NotesModel(
        title: titleController.text.trim(),
        subject: selectedSubject!,
        tags: tags,
        visibility: selectedVisibility,
        filePath: selectedFilePath,
        fileType: selectedFileType ?? '',
        fileSize: selectedFileSize,
        uploadedAt: DateTime.now(),
      );

      isLoading = false;
      return notes;
    } catch (e) {
      errorMessage = 'Failed to upload notes: ${e.toString()}';
      isLoading = false;
      return null;
    }
  }

  // Reset form
  void reset() {
    titleController.clear();
    selectedSubject = null;
    tags.clear();
    selectedVisibility = NotesVisibility.public;
    selectedFilePath = null;
    selectedFileName = null;
    selectedFileType = null;
    selectedFileSize = null;
    errorMessage = null;
  }

  // Clear error
  void clearError() {
    errorMessage = null;
  }

  // Dispose
  void dispose() {
    titleController.dispose();
  }
}
