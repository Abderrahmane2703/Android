import 'dart:io';
import 'dart:convert';
import 'package:sqlite3/sqlite3.dart';

// Simple HTTP server for University Database
class UniversityServer {
  Database? db;
  late HttpServer server;
  
  Future<void> start() async {
    // Initialize database
    await initDatabase();
    
    // Start HTTP server
    server = await HttpServer.bind('localhost', 8080);
    print('🎓 University Database Server Starting...');
    print('📊 Database initialized');
    print('🌐 Server running at: http://localhost:8080');
    print('📡 API endpoints available at: http://localhost:8080/api/');
    print('🔗 Web interface at: http://localhost:8080');
    
    await for (HttpRequest request in server) {
      await handleRequest(request);
    }
  }
  
  Future<void> initDatabase() async {
    try {
      db = sqlite3.open('my_university.db');
      
      // Create professors table
      db!.execute('''
        CREATE TABLE IF NOT EXISTS professors (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          name TEXT NOT NULL,
          email TEXT UNIQUE NOT NULL,
          department TEXT
        )
      ''');
      
      // Create lectures table
      db!.execute('''
        CREATE TABLE IF NOT EXISTS lectures (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          title TEXT NOT NULL,
          description TEXT,
          professor_id INTEGER,
          room TEXT,
          day TEXT,
          time TEXT,
          FOREIGN KEY(professor_id) REFERENCES professors(id)
        )
      ''');
      
      // Add sample data if empty
      final count = db!.select('SELECT COUNT(*) as count FROM professors').first['count'];
      if (count == 0) {
        db!.execute("INSERT INTO professors (name, email, department) VALUES ('Dr. John Smith', 'john@uni.edu', 'Computer Science')");
        db!.execute("INSERT INTO professors (name, email, department) VALUES ('Prof. Sarah Johnson', 'sarah@uni.edu', 'Mathematics')");
        db!.execute("INSERT INTO professors (name, email, department) VALUES ('Dr. Mike Brown', 'mike@uni.edu', 'Physics')");
        
        db!.execute("INSERT INTO lectures (title, description, professor_id, room, day, time) VALUES ('Programming 101', 'Basic programming', 1, 'CS101', 'Monday', '09:00')");
        db!.execute("INSERT INTO lectures (title, description, professor_id, room, day, time) VALUES ('Calculus', 'Math basics', 2, 'M201', 'Tuesday', '10:00')");
        db!.execute("INSERT INTO lectures (title, description, professor_id, room, day, time) VALUES ('Physics Lab', 'Laboratory work', 3, 'P301', 'Friday', '14:00')");
      }
      
      print('✅ Database initialized successfully');
    } catch (e) {
      print('❌ Database initialization failed: $e');
    }
  }
  
  Future<void> handleRequest(HttpRequest request) async {
    // Add CORS headers
    request.response.headers.add('Access-Control-Allow-Origin', '*');
    request.response.headers.add('Access-Control-Allow-Methods', 'GET, POST, DELETE, OPTIONS');
    request.response.headers.add('Access-Control-Allow-Headers', 'Content-Type');
    
    if (request.method == 'OPTIONS') {
      request.response.statusCode = 200;
      await request.response.close();
      return;
    }
    
    final path = request.uri.path;
    final method = request.method;
    
    try {
      if (path == '/') {
        await serveFile(request, 'web/index.html');
      } else if (path.startsWith('/.dart_tool/')) {
        // Serve compiled Dart files
        await serveFile(request, path.substring(1));
      } else if (path.startsWith('/web/')) {
        await serveFile(request, path.substring(1));
      } else if (path.startsWith('/api/')) {
        await handleApiRequest(request);
      } else {
        await serveFile(request, 'web$path');
      }
    } catch (e) {
      print('Error handling request: $e');
      await sendError(request, 500, 'Internal Server Error');
    }
  }
  
  Future<void> serveFile(HttpRequest request, String filePath) async {
    final file = File(filePath);
    
    if (await file.exists()) {
      final contents = await file.readAsBytes();
      
      // Set content type based on file extension
      if (filePath.endsWith('.html')) {
        request.response.headers.contentType = ContentType.html;
      } else if (filePath.endsWith('.css')) {
        request.response.headers.contentType = ContentType('text', 'css');
      } else if (filePath.endsWith('.js')) {
        request.response.headers.contentType = ContentType('application', 'javascript');
      } else if (filePath.endsWith('.map')) {
        request.response.headers.contentType = ContentType('application', 'json');
      }
      
      request.response.add(contents);
    } else {
      print('File not found: $filePath');
      request.response.statusCode = 404;
      request.response.write('File not found: $filePath');
    }
    
    await request.response.close();
  }
  
  Future<void> handleApiRequest(HttpRequest request) async {
    final path = request.uri.path;
    final method = request.method;
    
    if (path == '/api/health') {
      await sendJson(request, {'status': 'healthy', 'message': 'University Database API is running'});
    } else if (path == '/api/professors') {
      if (method == 'GET') {
        await getProfessors(request);
      } else if (method == 'POST') {
        await addProfessor(request);
      }
    } else if (path.startsWith('/api/professors/') && path.endsWith('/lectures')) {
      final professorId = int.tryParse(path.split('/')[3]);
      if (professorId != null) {
        await getLecturesByProfessor(request, professorId);
      }
    } else if (path.startsWith('/api/professors/')) {
      final professorId = int.tryParse(path.split('/')[3]);
      if (professorId != null) {
        if (method == 'DELETE') {
          await deleteProfessor(request, professorId);
        } else if (method == 'PUT') {
          await updateProfessor(request, professorId);
        }
      }
    } else if (path == '/api/lectures') {
      if (method == 'GET') {
        await getLectures(request);
      } else if (method == 'POST') {
        await addLecture(request);
      }
    } else if (path.startsWith('/api/lectures/')) {
      final lectureId = int.tryParse(path.split('/')[3]);
      if (lectureId != null) {
        if (method == 'DELETE') {
          await deleteLecture(request, lectureId);
        } else if (method == 'PUT') {
          await updateLecture(request, lectureId);
        }
      }
    } else {
      await sendError(request, 404, 'API endpoint not found');
    }
  }
  
  Future<void> getProfessors(HttpRequest request) async {
    try {
      final result = db!.select('SELECT * FROM professors');
      final professors = result.map((row) => {
        'id': row['id'],
        'name': row['name'],
        'email': row['email'],
        'department': row['department']
      }).toList();
      
      await sendJson(request, professors);
    } catch (e) {
      await sendError(request, 500, 'Error fetching professors: $e');
    }
  }
  
  Future<void> addProfessor(HttpRequest request) async {
    try {
      final body = await utf8.decoder.bind(request).join();
      final data = jsonDecode(body);
      
      if (data['name'] == null || data['email'] == null || data['department'] == null) {
        await sendError(request, 400, 'Missing required fields');
        return;
      }
      
      db!.execute(
        'INSERT INTO professors (name, email, department) VALUES (?, ?, ?)',
        [data['name'], data['email'], data['department']]
      );
      
      await sendJson(request, {
        'message': 'Professor added successfully',
        'professor': data
      });
    } catch (e) {
      await sendError(request, 500, 'Error adding professor: $e');
    }
  }
  
  Future<void> updateProfessor(HttpRequest request, int id) async {
    try {
      final body = await utf8.decoder.bind(request).join();
      final data = jsonDecode(body);
      
      if (data['name'] == null || data['email'] == null || data['department'] == null) {
        await sendError(request, 400, 'Missing required fields');
        return;
      }
      
      db!.execute(
        'UPDATE professors SET name = ?, email = ?, department = ? WHERE id = ?',
        [data['name'], data['email'], data['department'], id]
      );
      
      await sendJson(request, {
        'message': 'Professor updated successfully',
        'professor': data
      });
    } catch (e) {
      await sendError(request, 500, 'Error updating professor: $e');
    }
  }
  
  Future<void> deleteProfessor(HttpRequest request, int id) async {
    try {
      // Delete associated lectures first
      db!.execute('DELETE FROM lectures WHERE professor_id = ?', [id]);
      
      // Delete professor
      db!.execute('DELETE FROM professors WHERE id = ?', [id]);
      
      await sendJson(request, {'message': 'Professor deleted successfully'});
    } catch (e) {
      await sendError(request, 500, 'Error deleting professor: $e');
    }
  }
  
  Future<void> getLectures(HttpRequest request) async {
    try {
      final result = db!.select('SELECT * FROM lectures');
      final lectures = result.map((row) => {
        'id': row['id'],
        'title': row['title'],
        'description': row['description'],
        'professor_id': row['professor_id'],
        'room': row['room'],
        'day': row['day'],
        'time': row['time']
      }).toList();
      
      await sendJson(request, lectures);
    } catch (e) {
      await sendError(request, 500, 'Error fetching lectures: $e');
    }
  }
  
  Future<void> addLecture(HttpRequest request) async {
    try {
      final body = await utf8.decoder.bind(request).join();
      final data = jsonDecode(body);
      
      final requiredFields = ['title', 'description', 'professor_id', 'room', 'day', 'time'];
      for (final field in requiredFields) {
        if (data[field] == null) {
          await sendError(request, 400, 'Missing required field: $field');
          return;
        }
      }
      
      db!.execute(
        'INSERT INTO lectures (title, description, professor_id, room, day, time) VALUES (?, ?, ?, ?, ?, ?)',
        [data['title'], data['description'], data['professor_id'], data['room'], data['day'], data['time']]
      );
      
      await sendJson(request, {
        'message': 'Lecture added successfully',
        'lecture': data
      });
    } catch (e) {
      await sendError(request, 500, 'Error adding lecture: $e');
    }
  }
  
  Future<void> updateLecture(HttpRequest request, int id) async {
    try {
      final body = await utf8.decoder.bind(request).join();
      final data = jsonDecode(body);
      
      final requiredFields = ['title', 'description', 'professor_id', 'room', 'day', 'time'];
      for (final field in requiredFields) {
        if (data[field] == null) {
          await sendError(request, 400, 'Missing required field: $field');
          return;
        }
      }
      
      db!.execute(
        'UPDATE lectures SET title = ?, description = ?, professor_id = ?, room = ?, day = ?, time = ? WHERE id = ?',
        [data['title'], data['description'], data['professor_id'], data['room'], data['day'], data['time'], id]
      );
      
      await sendJson(request, {
        'message': 'Lecture updated successfully',
        'lecture': data
      });
    } catch (e) {
      await sendError(request, 500, 'Error updating lecture: $e');
    }
  }
  
  Future<void> deleteLecture(HttpRequest request, int id) async {
    try {
      db!.execute('DELETE FROM lectures WHERE id = ?', [id]);
      await sendJson(request, {'message': 'Lecture deleted successfully'});
    } catch (e) {
      await sendError(request, 500, 'Error deleting lecture: $e');
    }
  }
  
  Future<void> getLecturesByProfessor(HttpRequest request, int professorId) async {
    try {
      final result = db!.select('SELECT * FROM lectures WHERE professor_id = ?', [professorId]);
      final lectures = result.map((row) => {
        'id': row['id'],
        'title': row['title'],
        'description': row['description'],
        'professor_id': row['professor_id'],
        'room': row['room'],
        'day': row['day'],
        'time': row['time']
      }).toList();
      
      await sendJson(request, lectures);
    } catch (e) {
      await sendError(request, 500, 'Error fetching professor lectures: $e');
    }
  }
  
  Future<void> sendJson(HttpRequest request, dynamic data) async {
    request.response.headers.contentType = ContentType.json;
    request.response.write(jsonEncode(data));
    await request.response.close();
  }
  
  Future<void> sendError(HttpRequest request, int statusCode, String message) async {
    request.response.statusCode = statusCode;
    request.response.headers.contentType = ContentType.json;
    request.response.write(jsonEncode({'error': message}));
    await request.response.close();
  }
  
  void stop() {
    server.close();
    db?.dispose();
  }
}

void main() async {
  final server = UniversityServer();
  await server.start();
}