import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'package:intl/intl.dart';
import 'package:daily_capture/models/photo_model.dart';
import 'package:daily_capture/helpers/db_helper.dart';
import 'package:daily_capture/helpers/notification_helper.dart';
import 'package:google_fonts/google_fonts.dart';

class GalleryScreen extends StatefulWidget {
  final DateTime selectedDate; // The date for which the gallery is displayed

  const GalleryScreen({super.key, required this.selectedDate});

  @override
  State<GalleryScreen> createState() => _GalleryScreenState();
}

class _GalleryScreenState extends State<GalleryScreen> {
  List<Photo> _photos = []; // List to hold photos for the selected date
  bool _isLoading = true; // To show loading indicator while fetching photos
  final ImagePicker _picker = ImagePicker(); // ImagePicker instance

  @override
  void initState() {
    super.initState();
    _loadPhotos(); // Load photos when the screen initializes
  }

  // Loads photos from the database for the selected date
  Future<void> _loadPhotos() async {
    setState(() {
      _isLoading = true; // Set loading to true before fetching
    });
    try {
      final String formattedDate = DateFormat(
        'yyyy-MM-dd',
      ).format(widget.selectedDate);
      final List<Photo> loadedPhotos = await DbHelper.getPhotosForDate(
        formattedDate,
      );
      setState(() {
        _photos = loadedPhotos; // Update the photo list
        _isLoading = false; // Set loading to false after fetching
      });
    } catch (e) {
      debugPrint('Error loading photos: $e');
      setState(() {
        _isLoading = false;
      });
      _showMessage('Failed to load photos.', isError: true);
    }
  }

  // Shows a snackbar message to the user
  void _showMessage(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red : Colors.green,
      ),
    );
  }

  // Handles adding a photo from either camera or gallery
  Future<void> _addPhoto(ImageSource source) async {
    // Check if the selected date is in the past
    final DateTime today = DateTime.now();
    final DateTime selectedDateWithoutTime = DateTime(
      widget.selectedDate.year,
      widget.selectedDate.month,
      widget.selectedDate.day,
    );
    final DateTime todayWithoutTime = DateTime(
      today.year,
      today.month,
      today.day,
    );

    if (selectedDateWithoutTime.isBefore(todayWithoutTime)) {
      _showMessage('You can’t add photos to past dates.', isError: true);
      return;
    }

    try {
      final XFile? pickedFile = await _picker.pickImage(source: source);

      if (pickedFile != null) {
        // Get the application's documents directory
        final Directory appDocDir = await getApplicationDocumentsDirectory();
        final String appDocPath = appDocDir.path;

        // Create a unique file name using timestamp
        final String fileName =
            '${DateTime.now().millisecondsSinceEpoch}_${p.basename(pickedFile.path)}';
        final String newPath = p.join(appDocPath, fileName);

        // Copy the picked image to the application's directory
        final File newImage = await File(pickedFile.path).copy(newPath);

        // Format the date for database storage
        final String formattedDate = DateFormat(
          'yyyy-MM-dd',
        ).format(widget.selectedDate);

        // Create a new Photo object
        final Photo newPhoto = Photo(date: formattedDate, path: newImage.path);

        // Insert the photo into the database
        await DbHelper.insertPhoto(newPhoto);

        // If the photo is for a future date, schedule a notification
        if (selectedDateWithoutTime.isAfter(todayWithoutTime)) {
          await NotificationHelper.scheduleNotification(
            widget.selectedDate,
            'photo_reminder_${formattedDate}', // Unique payload
          );
          _showMessage(
            'Photo added and reminder set for ${DateFormat('MMM d').format(widget.selectedDate)}!',
          );
        } else {
          _showMessage('Photo added successfully!');
        }

        // Reload photos to update the UI
        _loadPhotos();
      }
    } catch (e) {
      debugPrint('Error picking or saving image: $e');
      _showMessage('Failed to add photo.', isError: true);
    }
  }

  // Deletes a photo from the database and local storage.
  Future<void> _deletePhoto(Photo photo) async {
    try {
      // Delete from the database
      if (photo.id != null) {
        await DbHelper.deletePhoto(photo.id!);
      }

      // Delete the file from local storage
      final File file = File(photo.path);
      if (await file.exists()) {
        await file.delete();
      }

      // Reload photos to update the UI
      await _loadPhotos();
      Navigator.of(context).pop(); // Close the full-screen view
      _showMessage('Photo deleted successfully!');
    } catch (e) {
      debugPrint('Error deleting photo: $e');
      _showMessage('Failed to delete photo.', isError: true);
    }
  }

  // Displays a modal bottom sheet for choosing camera or gallery
  void _showImageSourceOptions() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent, // Make background transparent
      builder: (BuildContext bc) {
        return Container(
          decoration: BoxDecoration(
            color: Theme.of(context).canvasColor,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          ),
          padding: const EdgeInsets.all(20),
          child: Wrap(
            children: <Widget>[
              ListTile(
                leading: const Icon(
                  Icons.camera_alt,
                  color: Colors.deepPurpleAccent,
                ),
                title: Text(
                  'Take Photo',
                  style: GoogleFonts.poppins(
                    fontWeight: FontWeight.w500,
                    fontSize: 16,
                  ),
                ),
                onTap: () {
                  _addPhoto(ImageSource.camera);
                  Navigator.pop(context);
                },
              ),
              ListTile(
                leading: const Icon(
                  Icons.photo_library,
                  color: Colors.deepPurpleAccent,
                ),
                title: Text(
                  'Choose from Gallery',
                  style: GoogleFonts.poppins(
                    fontWeight: FontWeight.w500,
                    fontSize: 16,
                  ),
                ),
                onTap: () {
                  _addPhoto(ImageSource.gallery);
                  Navigator.pop(context);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  // Shows the full-screen image view.
  void _showFullScreenImage(Photo photo) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Stack(
          children: [
            // Background with the image
            Positioned.fill(
              child: Image.file(
                File(photo.path),
                fit: BoxFit.contain, // Fit the image within the screen
              ),
            ),
            // Floating Action Button to delete the photo
            Positioned(
              bottom: 20,
              right: 20,
              child: FloatingActionButton(
                onPressed: () => _showDeleteConfirmationDialog(
                  context,
                  photo,
                ), // Call the new confirmation dialog
                backgroundColor: Colors.red,
                tooltip: 'Delete Photo',
                child: const Icon(Icons.delete, color: Colors.white),
              ),
            ),
            // Back button in the top left
            Positioned(
              top: 40,
              left: 10,
              child: IconButton(
                icon: const Icon(
                  Icons.arrow_back,
                  color: Colors.white,
                  size: 30,
                ),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ),
          ],
        );
      },
    );
  }

  // New method: Shows a confirmation dialog before deleting.
  Future<void> _showDeleteConfirmationDialog(
    BuildContext context,
    Photo photo,
  ) async {
    return showDialog<void>(
      context: context,
      barrierDismissible: false, // User must tap a button to dismiss
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(
            'Confirm Deletion',
            style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
          ),
          content: SingleChildScrollView(
            child: ListBody(
              children: <Widget>[
                Text(
                  'Are you sure you want to delete this photo?',
                  style: GoogleFonts.poppins(),
                ),
              ],
            ),
          ),
          actions: <Widget>[
            TextButton(
              child: Text(
                'Cancel',
                style: GoogleFonts.poppins(
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
              onPressed: () {
                Navigator.of(context).pop(); // Dismiss the dialog
              },
            ),
            TextButton(
              child: Text(
                'Delete',
                style: GoogleFonts.poppins(color: Colors.red),
              ),
              onPressed: () {
                Navigator.of(context).pop(); // Dismiss the confirmation dialog
                _deletePhoto(photo); // Proceed with the deletion
              },
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          DateFormat('EEEE, MMMM d, yyyy').format(widget.selectedDate),
        ),
        centerTitle: true,
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(),
            ) // Show loading indicator
          : _photos.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.image_not_supported_outlined,
                    size: 80,
                    color: Colors.grey[400],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No photos yet for this day!',
                    style: GoogleFonts.poppins(
                      fontSize: 18,
                      color: Colors.grey[600],
                    ),
                  ),
                  Text(
                    'Tap the + button to add one.',
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      color: Colors.grey[500],
                    ),
                  ),
                ],
              ),
            )
          : GridView.builder(
              padding: const EdgeInsets.all(8.0),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3, // 3 photos per row
                crossAxisSpacing: 8.0, // Horizontal spacing
                mainAxisSpacing: 8.0, // Vertical spacing
                childAspectRatio: 1.0, // Square aspect ratio for photos
              ),
              itemCount: _photos.length,
              itemBuilder: (context, index) {
                final photo = _photos[index];
                return GestureDetector(
                  onTap: () => _showFullScreenImage(photo),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(
                      8.0,
                    ), // Rounded corners for images
                    child: Image.file(
                      File(photo.path),
                      fit: BoxFit.cover, // Cover the entire space
                      width: double.infinity,
                      height: double.infinity,
                      errorBuilder: (context, error, stackTrace) {
                        // Placeholder for broken images
                        return Container(
                          color: Colors.grey[200],
                          child: Icon(
                            Icons.broken_image,
                            color: Colors.grey[400],
                          ),
                        );
                      },
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showImageSourceOptions, // Show options to add photo
        tooltip: 'Add Photo',
        child: const Icon(Icons.add),
      ),
    );
  }
}
