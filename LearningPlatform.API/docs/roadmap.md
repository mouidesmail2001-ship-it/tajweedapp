# خارطة طريق لفهم ديناميكية المشروع

## نظرة عامة على المعمارية
- الطبقات الأساسية:
  - Domain: نماذج البيانات (Entities) مثل [User](file:///c:/Users/pro/Documents/A%20FLUTTER_APP%20مشروع%20تخرج%20تجويد/TAGWEED_APP/LearningPlatform.Domain/Entities/User.cs), [Unit](file:///c:/Users/pro/Documents/A%20FLUTTER_APP%20مشروع%20تخرج%20تجويد/TAGWEED_APP/LearningPlatform.Domain/Entities/Unit.cs), [Lesson](file:///c:/Users/pro/Documents/A%20FLUTTER_APP%20مشروع%20تخرج%20تجويد/TAGWEED_APP/LearningPlatform.Domain/Entities/Lesson.cs), [Quiz](file:///c:/Users/pro/Documents/A%20FLUTTER_APP%20مشروع%20تخرج%20تجويد/TAGWEED_APP/LearningPlatform.Domain/Entities/Quiz.cs), [Question](file:///c:/Users/pro/Documents/A%20FLUTTER_APP%20مشروع%20تخرج%20تجويد/TAGWEED_APP/LearningPlatform.Domain/Entities/Question.cs).
  - Infrastructure: الوصول للبيانات والخدمات عبر EF Core، مثل [ApplicationDbContext](file:///c:/Users/pro/Documents/A%20FLUTTER_APP%20مشروع%20تخرج%20تجويد/TAGWEED_APP/LearningPlatform.Infrastructure/Data/ApplicationDbContext.cs) و[QuizService](file:///c:/Users/pro/Documents/A%20FLUTTER_APP%20مشروع%20تخرج%20تجويد/TAGWEED_APP/LearningPlatform.Infrastructure/Services/QuizService.cs).
  - Application: العقود (Interfaces) وDTOs، مثل [IQuizService](file:///c:/Users/pro/Documents/A%20FLUTTER_APP%20مشروع%20تخرج%20تجويد/TAGWEED_APP/LearningPlatform.Application/Interfaces/Services/IQuizService.cs) و[QuizDto](file:///c:/Users/pro/Documents/A%20FLUTTER_APP%20مشروع%20تخرج%20تجويد/TAGWEED_APP/LearningPlatform.Application/DTOs/Quizzes/QuizDto.cs).
  - API: نقاط النهاية (Controllers) مثل [QuizzesController](file:///c:/Users/pro/Documents/A%20FLUTTER_APP%20مشروع%20تخرج%20تجويد/TAGWEED_APP/LearningPlatform.API/Controllers/QuizzesController.cs) و[QuestionsController](file:///c:/Users/pro/Documents/A%20FLUTTER_APP%20مشروع%20تخرج%20تجويد/TAGWEED_APP/LearningPlatform.API/Controllers/QuestionsController.cs).
- تطبيق Flutter: شاشات + BLoC + مستودعات تربط بالـ API:
  - شاشات: [available_quizzes_page.dart](file:///c:/Users/pro/Documents/A%20FLUTTER_APP%20مشروع%20تخرج%20تجويد/TAGWEED_APP/learning_platform_app/lib/screens/available_quizzes_page.dart), [quizzes_management_page.dart](file:///c:/Users/pro/Documents/A%20FLUTTER_APP%20مشروع%20تخرج%20تجويد/TAGWEED_APP/learning_platform_app/lib/screens/quizzes_management_page.dart), [quiz_taking_page.dart](file:///c:/Users/pro/Documents/A%20FLUTTER_APP%20مشروع%20تخرج%20تجويد/TAGWEED_APP/learning_platform_app/lib/screens/quiz_taking_page.dart), [quiz_result_page.dart](file:///c:/Users/pro/Documents/A%20FLUTTER_APP%20مشروع%20تخرج%20تجويد/TAGWEED_APP/learning_platform_app/lib/screens/quiz_result_page.dart).
- ويدجت التسجيل الصوتي: [audio_recorder_widget.dart](file:///c:/Users/pro/Documents/A%20FLUTTER_APP%20مشروع%20تخرج%20تجويد/TAGWEED_APP/learning_platform_app/lib/widgets/audio_recorder_widget.dart).
  - BLoC: [quizzes_bloc.dart](file:///c:/Users/pro/Documents/A%20FLUTTER_APP%20مشروع%20تخرج%20تجويد/TAGWEED_APP/learning_platform_app/lib/presentation/bloc/quizzes/quizzes_bloc.dart), [quizzes_event.dart](file:///c:/Users/pro/Documents/A%20FLUTTER_APP%20مشروع%20تخرج%20تجويد/TAGWEED_APP/learning_platform_app/lib/presentation/bloc/quizzes/quizzes_event.dart), [quizzes_state.dart](file:///c:/Users/pro/Documents/A%20FLUTTER_APP%20مشروع%20تخرج%20تجويد/TAGWEED_APP/learning_platform_app/lib/presentation/bloc/quizzes/quizzes_state.dart).
  - المستودعات: [quizzes_repository_impl.dart](file:///c:/Users/pro/Documents/A%20FLUTTER_APP%20مشروع%20تخرج%20تجويد/TAGWEED_APP/learning_platform_app/lib/data/repositories/quizzes_repository_impl.dart), الواجهة: [quizzes_repository.dart](file:///c:/Users/pro/Documents/A%20FLUTTER_APP%20مشروع%20تخرج%20تجويد/TAGWEED_APP/learning_platform_app/lib/domain/repositories/quizzes_repository.dart).

## نقاط الدخول والتكوين
- بدء تشغيل الـ API: [Program.cs](file:///c:/Users/pro/Documents/A%20FLUTTER_APP%20مشروع%20تخرج%20تجويد/TAGWEED_APP/LearningPlatform.API/Program.cs)
  - تكوين JWT + سياسات الأدوار (Admin/Student).
  - تسجيل الخدمات عبر AddInfrastructure وAddApplication.
  - تهيئة قاعدة البيانات وبذور البيانات عبر DataSeeder.

## قاعدة البيانات والعلاقات
- السياق: [ApplicationDbContext.cs](file:///c:/Users/pro/Documents/A%20FLUTTER_APP%20مشروع%20تخرج%20تجويد/TAGWEED_APP/LearningPlatform.Infrastructure/Data/ApplicationDbContext.cs)
  - الجداول: Units, Lessons, LessonContents, Quizzes, Questions, QuizAttempts, StudentAnswers, StudentProgress, Certificates, Notifications.
  - علاقات رئيسية:
    - Unit 1..N Lesson، Lesson 1..N LessonContent، Lesson 1..N Quiz، Quiz 1..N Question.
    - User 1..N QuizAttempt، QuizAttempt 1..N StudentAnswer، Question 1..N StudentAnswer (NoAction).
    - User N..N Lesson عبر UserLesson (PK مركّب).
    - Unique قيود: (StudentId, UnitId) في StudentProgress وCertificate.

## الخدمات (Infrastructure Services)
- إدارة الاختبارات: [QuizService.cs](file:///c:/Users/pro/Documents/A%20FLUTTER_APP%20مشروع%20تخرج%20تجويد/TAGWEED_APP/LearningPlatform.Infrastructure/Services/QuizService.cs)
  - استرجاع/إنشاء/تحديث/حذف الاختبارات.
  - إدارة الأسئلة.
  - بدء محاولة الطالب وإرجاع الأسئلة: StartAttemptAsync.
- إدارة الدروس: [LessonService.cs](file:///c:/Users/pro/Documents/A%20FLUTTER_APP%20مشروع%20تخرج%20تجويد/TAGWEED_APP/LearningPlatform.Infrastructure/Services/LessonService.cs)
- الشهادات: [CertificateService.cs](file:///c:/Users/pro/Documents/A%20FLUTTER_APP%20مشروع%20تخرج%20تجويد/TAGWEED_APP/LearningPlatform.Infrastructure/Services/CertificateService.cs)
- الإشعارات: [NotificationService.cs](file:///c:/Users/pro/Documents/A%20FLUTTER_APP%20مشروع%20تخرج%20تجويد/TAGWEED_APP/LearningPlatform.Infrastructure/Services/NotificationService.cs)
- الوحدات: [UnitService.cs](file:///c:/Users/pro/Documents/A%20FLUTTER_APP%20مشروع%20تخرج%20تجويد/TAGWEED_APP/LearningPlatform.Infrastructure/Services/UnitService.cs)

## الـ API (Controllers)
- الاختبارات: [QuizzesController.cs](file:///c:/Users/pro/Documents/A%20FLUTTER_APP%20مشروع%20تخرج%20تجويد/TAGWEED_APP/LearningPlatform.API/Controllers/QuizzesController.cs)
  - GET by-lesson, POST create, PUT update, DELETE، GET available.
- محاولات الاختبارات: [QuizAttemptsController.cs](file:///c:/Users/pro/Documents/A%20FLUTTER_APP%20مشروع%20تخرج%20تجويد/TAGWEED_APP/LearningPlatform.API/Controllers/QuizAttemptsController.cs)
  - POST start لبدء محاولة الطالب.
- الأسئلة: [QuestionsController.cs](file:///c:/Users/pro/Documents/A%20FLUTTER_APP%20مشروع%20تخرج%20تجويد/TAGWEED_APP/LearningPlatform.API/Controllers/QuestionsController.cs)
- الدروس: [LessonsController.cs](file:///c:/Users/pro/Documents/A%20FLUTTER_APP%20مشروع%20تخرج%20تجويد/TAGWEED_APP/LearningPlatform.API/Controllers/LessonsController.cs)
- الوحدات: [UnitsController.cs](file:///c:/Users/pro/Documents/A%20FLUTTER_APP%20مشروع%20تخرج%20تجويد/TAGWEED_APP/LearningPlatform.API/Controllers/UnitsController.cs)
- الإشعارات: [NotificationsController.cs](file:///c:/Users/pro/Documents/A%20FLUTTER_APP%20مشروع%20تخرج%20تجويد/TAGWEED_APP/LearningPlatform.API/Controllers/NotificationsController.cs)
- الشهادات: [CertificatesController.cs](file:///c:/Users/pro/Documents/A%20FLUTTER_APP%20مشروع%20تخرج%20تجويد/TAGWEED_APP/LearningPlatform.API/Controllers/CertificatesController.cs)

## تدفق عمل كامل: “بدء اختبار” للطالب
1. Flutter يعرض الاختبارات المتاحة: [available_quizzes_page.dart](file:///c:/Users/pro/Documents/A%20FLUTTER_APP%20مشروع%20تخرج%20تجويد/TAGWEED_APP/learning_platform_app/lib/screens/available_quizzes_page.dart).
2. عند الضغط “بدء”، الـ Bloc يستدعي startQuiz عبر Repository: [quizzes_repository_impl.dart](file:///c:/Users/pro/Documents/A%20FLUTTER_APP%20مشروع%20تخرج%20تجويد/TAGWEED_APP/learning_platform_app/lib/data/repositories/quizzes_repository_impl.dart).
3. الـ API يستقبل الطلب: [QuizAttemptsController.cs:Start](file:///c:/Users/pro/Documents/A%20FLUTTER_APP%20مشروع%20تخرج%20تجويد/TAGWEED_APP/LearningPlatform.API/Controllers/QuizAttemptsController.cs).
4. الخدمة تُنشئ محاولة وتُرجع الأسئلة: [QuizService.cs:StartAttemptAsync](file:///c:/Users/pro/Documents/A%20FLUTTER_APP%20مشروع%20تخرج%20تجويد/TAGWEED_APP/LearningPlatform.Infrastructure/Services/QuizService.cs).
5. Flutter يعرض صفحة تنفيذ الاختبار: [quiz_taking_page.dart](file:///c:/Users/pro/Documents/A%20FLUTTER_APP%20مشروع%20تخرج%20تجويد/TAGWEED_APP/learning_platform_app/lib/screens/quiz_taking_page.dart) ويُرسل الإجابات ثم يُظهر النتيجة: [quiz_result_page.dart](file:///c:/Users/pro/Documents/A%20FLUTTER_APP%20مشروع%20تخرج%20تجويد/TAGWEED_APP/learning_platform_app/lib/screens/quiz_result_page.dart).

## المصادقة والأدوار
- تكوين JWT وسياسات الوصول: [Program.cs](file:///c:/Users/pro/Documents/A%20FLUTTER_APP%20مشروع%20تخرج%20تجويد/TAGWEED_APP/LearningPlatform.API/Program.cs).
- Endpoints محمية بـ [Authorize(Roles = "Admin"/"Student")]: مثال [QuizzesController](file:///c:/Users/pro/Documents/A%20FLUTTER_APP%20مشروع%20تخرج%20تجويد/TAGWEED_APP/LearningPlatform.API/Controllers/QuizzesController.cs).

## نقاط للمناقشة
- لماذا الطبقات الأربع؟ لفصل المسؤوليات وسهولة الاختبار والتوسعة.
- لماذا EF Core؟ يدير العلاقات والهجرات ويبسّط الوصول للبيانات.
- لماذا JWT؟ لتأمين الـ API وإدارة الصلاحيات حسب الدور.
- ضمان النزاهة: قيود فريدة، مؤشرات، وسياسات حذف (Cascade/NoAction).

## كيفية استكشاف ميزة جديدة بسرعة
- ابدأ بالواجهة (Flutter screen) → تتبّع الأحداث في BLoC → راجع Repository → حدّد Endpoint في Controller → راجع Service → راجع الكيانات وDbContext.
