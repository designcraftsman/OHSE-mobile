# Medical Documents Mobile Interface

This implementation adds medical documents functionality to the Flutter mobile app, mirroring the web interface capabilities.

## Features Implemented

### ✅ Core Functionality
- **Complete Data Models**: Full `MedicalDocument` model with all fields from web version
- **API Integration**: Full CRUD operations for medical documents
- **Advanced Search**: Multi-field search with filters (name, registration number, job title, gender)
- **Smart Sorting**: Multiple sorting options (name A-Z/Z-A, registration number, recent first)
- **Mobile-Optimized UI**: Card-based layout optimized for mobile screens

### ✅ UI Components
- **Expandable Filters**: Collapsible search interface to save screen space
- **Statistics Cards**: Quick overview of document counts
- **Responsive Design**: Adapts to different screen sizes
- **Material Design**: Consistent with app's theme and color scheme
- **Loading States**: Proper loading indicators and error handling

### ✅ Navigation Integration
- Added to Doctor Dashboard drawer menu
- Route definitions in main.dart
- Demo screen for testing and showcase

## Files Created/Modified

### New Files
```
lib/shared/models/medical_document.dart
lib/features/medical_documents/medical_documents_list_screen.dart
lib/features/medical_documents/medical_documents_demo_screen.dart
```

### Modified Files
```
lib/shared/services/api_service.dart - Added medical documents API methods
lib/features/dashboards/doctor_dashboard_screen.dart - Added navigation
lib/main.dart - Added routes
```

## API Endpoints Used

The mobile app integrates with the following endpoints:

- `GET /medical-document` - Get all documents
- `GET /medical-document/{id}` - Get specific document
- `GET /medical-document/employee/{employeeId}` - Get document by employee
- `GET /medical-document/search` - Search with filters
- `POST /medical-document/employee/{employeeId}` - Create new document
- `PUT /medical-document/{id}` - Update document
- `DELETE /medical-document/{id}` - Delete document
- `POST /medical-document/{id}/files` - Upload files
- `GET /medical-document/{id}/file/{gridFsId}` - Download files

## Usage

### For Doctors
1. Open the app and login as a doctor
2. Access the side drawer menu
3. Select "Documents médicaux" to view all medical documents
4. Use filters to search specific documents
5. Tap on documents to view details (placeholder - to be implemented)

### Testing
- Use "Demo Documents" option in the drawer for a guided introduction
- Direct routes available: `/medical_documents` and `/medical_documents_demo`

## Data Structure

The `MedicalDocument` model includes all fields from the web version:

- **Personal Info**: Name, gender, birth date, job title, registration number
- **Medical History**: Diseases, surgeries, accidents, occupational diseases
- **Family History**: Ascendants, spouse, children, collaterals
- **Physical Examination**: Height, weight, vision, hearing
- **Body Systems**: Respiratory, circulatory, musculoskeletal, etc.
- **Specialized Examinations**: Custom examinations and vaccinations
- **Work Information**: Work history and current work record
- **Files**: Additional document attachments

## Next Steps (Not Implemented)

1. **Document Details View**: Full document viewing screen
2. **Document Creation**: Form for creating new medical documents
3. **Document Editing**: Form for updating existing documents
4. **File Management**: Upload/download/view attached files
5. **Offline Support**: Cache documents for offline viewing
6. **Push Notifications**: Alerts for document updates
7. **Print/Export**: PDF generation and sharing

## Technical Notes

- Uses Provider for state management
- Follows existing app architecture patterns
- Implements proper error handling and loading states
- Responsive design with Material Design principles
- Optimized for mobile performance

## Color Scheme

The interface uses the app's primary color scheme:
- **Primary**: `#8B4A6B` (Bordeaux)
- **Secondary**: `#B8956A` (Beige/Gold)
- **Background**: Gradient with white cards
- **Status Colors**: Green (success), Red (error), Orange (warning)

## Dependencies

No additional dependencies were added. The implementation uses existing packages:
- `flutter/material.dart`
- `provider`
- `dio` (for API calls)
- Existing app models and services