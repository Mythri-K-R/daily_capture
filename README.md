DailyCapture
DailyCapture is a personal photo journal app built with Flutter. It provides a clean, modern calendar interface to help you capture and organize memories by day. You can add photos to today or future dates and get local notifications to remind you of your planned captures.

✨ Features
Monthly Calendar View: A beautiful and modern calendar that lets you swipe between months.

Photo Gallery: Tapping a date opens a gallery to view photos for that specific day.

Easy Photo Addition: Add photos from your camera or gallery.

Photo Management: View photos in full screen, with options to share or delete them.

Smart Reminders: Get a local notification at 8:00 AM for photos you scheduled for future dates.

Visual Indicators: See at a glance which dates have photos with a small indicator on the calendar.

🛠️ Technical Stack & Dependencies
The app is built using the Flutter framework and relies on the following key packages:

table_calendar: For the elegant and interactive calendar UI.

sqflite: To store photo paths and dates in a local SQLite database.

image_picker: To select images from the gallery or take new photos with the camera.

flutter_local_notifications: To schedule and display local notifications.

path_provider: To handle local file system paths for storing images.

share_plus: To provide native sharing functionality for photos.

google_fonts: For a consistent and modern typography.

🚀 Installation & Setup
Clone the repository:

git clone https://github.com/Mythri-K-R/daily_capture.git
cd daily_capture

Install dependencies:

flutter pub get

Android-specific setup:

Open android/app/src/main/AndroidManifest.xml.

Add the necessary permissions for camera, storage, and notifications within the <manifest> tag.

Add the required <receiver> tags for notifications within the <application> tag.

iOS-specific setup:

Open ios/Runner/Info.plist.

Add the NSCameraUsageDescription, NSPhotoLibraryUsageDescription, and NSPhotoLibraryAddUsageDescription keys with their respective descriptions to the file.

Run the app:

flutter run

📸 Screenshots
(You can add screenshots or a GIF of the app here.)

💡 Future Improvements
Photo Captions: Allow users to add captions or notes to their photos.

Search Functionality: Implement a search feature to find photos by date or keyword.

Customizable Notifications: Let users change the time of the daily reminder notification.
