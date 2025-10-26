# 🎓 University Database System

A modern full-stack web application for managing university professors and lectures, built with Dart backend and JavaScript frontend with a beautiful glass-morphism UI.

## 🌟 Features

### ✨ Web Interface
- **Modern Design**: Beautiful glass-morphism UI with responsive layout
- **Interactive Cards**: Intuitive navigation with hover effects
- **Modal Forms**: User-friendly forms for adding and editing data
- **Edit Functionality**: In-place editing for professors and lectures
- **Real-time Updates**: Automatic list refreshing after operations
- **Mobile-Friendly**: Works perfectly on all devices

### 🔧 Backend
- **Dart HTTP Server**: Native Dart server using dart:io
- **RESTful API**: Complete CRUD operations via HTTP endpoints
- **SQLite Database**: Persistent data storage in `my_university.db`
- **Error Handling**: Comprehensive error responses
- **CORS Support**: Cross-origin requests enabled

### 📊 Data Management
- **Professors**: Add, view, edit, delete professors with department info
- **Lectures**: Manage lectures with scheduling and room assignments
- **Relationships**: Automatic handling of professor-lecture associations
- **Sample Data**: Pre-populated with example data for testing

## 🏗️ Architecture

```
├── web/                    # Frontend (HTML/CSS/JavaScript)
│   ├── index.html         # Main web interface with JavaScript
│   └── styles.css         # Modern styling with animations
├── server.dart            # Dart HTTP server backend
├── pubspec.yaml           # Dart dependencies
├── my_university.db       # SQLite database file
└── README.md             # This file
```

## 🚀 Getting Started

### Prerequisites
- Dart SDK 3.0.0+
- Modern web browser

### Installation & Setup

1. **Clone or download the project**
   ```bash
   cd University-Database-System
   ```

2. **Install Dart dependencies**
   ```bash
   dart pub get
   ```

3. **Start the backend server**
   ```bash
   dart run server.dart
   ```
   
   You should see:
   ```
   🎓 University Database Server Starting...
   📊 Database initialized
   🌐 Server running at: http://localhost:8080
   📡 API endpoints available at: http://localhost:8080/api/
   🔗 Web interface at: http://localhost:8080
   ```

4. **Open the web application**
   
   Navigate to: `http://localhost:8080`

## 📡 API Endpoints

### Professors
- `GET /api/professors` - Get all professors
- `POST /api/professors` - Add new professor
- `PUT /api/professors/{id}` - Update professor
- `DELETE /api/professors/{id}` - Delete professor and their lectures
- `GET /api/professors/{id}/lectures` - Get lectures by professor

### Lectures
- `GET /api/lectures` - Get all lectures
- `POST /api/lectures` - Add new lecture
- `PUT /api/lectures/{id}` - Update lecture
- `DELETE /api/lectures/{id}` - Delete lecture

### Utility
- `GET /api/health` - Health check endpoint

## 🗄️ Database Schema

### Professors Table
| Column     | Type    | Description           |
|------------|---------|----------------------|
| id         | INTEGER | Primary key (auto)   |
| name       | TEXT    | Professor name       |
| email      | TEXT    | Email (unique)       |
| department | TEXT    | Department name      |

### Lectures Table
| Column        | Type    | Description              |
|---------------|---------|--------------------------|
| id            | INTEGER | Primary key (auto)       |
| title         | TEXT    | Lecture title            |
| description   | TEXT    | Lecture description      |
| professor_id  | INTEGER | Foreign key to professor |
| room          | TEXT    | Room location            |
| day           | TEXT    | Day of week              |
| time          | TEXT    | Time (HH:MM format)      |

## 💻 Usage Examples

### Adding a Professor
1. Click "Add Professor" card
2. Fill in name, email, and department
3. Click "Add Professor" button
4. Data is saved to SQLite database

### Editing Data
- **Edit Professor**: Click "Edit" button on any professor to modify their information
- **Edit Lecture**: Click "Edit" button on any lecture to update details
- **Auto-refresh**: Lists automatically refresh after any operation

### Managing Lectures
1. Click "Add Lecture" card
2. Select professor from dropdown
3. Fill in lecture details (title, description, room, day, time)
4. Submit to save to database

### Viewing Data
- **View Professors**: See all professors with options to edit, delete, or view their lectures
- **View Lectures**: Browse all lectures with edit/delete options
- **Professor Lectures**: Click "View Lectures" on any professor to see their specific lectures

## 🎨 Design Features

- **Glass-morphism**: Modern frosted glass effect
- **Gradient Backgrounds**: Beautiful color transitions
- **Smooth Animations**: Hover effects and transitions
- **Typography**: Clean, readable Inter font
- **Color Scheme**: Professional blue/purple gradient palette
- **Responsive Grid**: Adapts to any screen size

## 🔧 Development

### Project Structure
- **Frontend**: Pure HTML/CSS/JavaScript (no frameworks)
- **Backend**: Dart HTTP server with SQLite
- **Database**: SQLite for simplicity and portability
- **Styling**: Modern CSS with custom animations

### API Testing
Use tools like curl or Postman to test endpoints:

```bash
# Get all professors
curl http://localhost:8080/api/professors

# Add a professor
curl -X POST http://localhost:8080/api/professors \
  -H "Content-Type: application/json" \
  -d '{"name":"Dr. Jane Doe","email":"jane@uni.edu","department":"Biology"}'

# Update a professor
curl -X PUT http://localhost:8080/api/professors/1 \
  -H "Content-Type: application/json" \
  -d '{"name":"Dr. Jane Smith","email":"jane@uni.edu","department":"Biology"}'
```

## 🛠️ Technologies Used

- **Frontend**: HTML5, CSS3, JavaScript (ES6+)
- **Backend**: Dart with native HTTP server
- **Database**: SQLite3
- **Styling**: Custom CSS with modern design patterns
- **API**: RESTful design with JSON responses

## 📝 Sample Data

The application comes pre-loaded with:
- 3 Sample professors (Computer Science, Mathematics, Physics)
- 3 Sample lectures with realistic scheduling

## 🚀 Future Enhancements

- [x] Edit/Update functionality for professors and lectures
- [ ] Search and filter capabilities
- [ ] Export data to CSV/PDF
- [ ] User authentication and authorization
- [ ] Advanced scheduling features
- [ ] Email notifications
- [ ] Dashboard analytics
- [ ] Bulk import/export

## 🤝 Contributing

Feel free to fork this project and submit pull requests for any improvements!

## 📄 License

This project is open source and available under the MIT License.