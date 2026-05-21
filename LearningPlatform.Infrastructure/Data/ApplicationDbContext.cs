using LearningPlatform.Domain.Entities;
using Microsoft.AspNetCore.Identity.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore;

namespace LearningPlatform.Infrastructure.Data;

public class ApplicationDbContext : IdentityDbContext<User>
{
    public ApplicationDbContext(DbContextOptions<ApplicationDbContext> options)
        : base(options)
    {
    }

    protected override void OnModelCreating(ModelBuilder builder)
    {
        base.OnModelCreating(builder);

        builder.Entity<User>(entity =>
        {
            entity.Property(u => u.FirstName).IsRequired().HasMaxLength(100);
            entity.Property(u => u.LastName).IsRequired().HasMaxLength(100);
            entity.Property(u => u.IsActive).HasDefaultValue(true);
            entity.Property(u => u.CreatedAt).HasDefaultValueSql("GETDATE()");
        });

        builder.Entity<Unit>(entity =>
        {
            entity.Property(x => x.Title).IsRequired().HasMaxLength(200);
            entity.Property(x => x.Description).HasMaxLength(2000);
            entity.Property(x => x.IsActive).HasDefaultValue(true);
            entity.HasIndex(x => x.Order);
        });

        builder.Entity<Lesson>(entity =>
        {
            entity.Property(x => x.Title).IsRequired().HasMaxLength(200);
            entity.Property(x => x.Description).HasMaxLength(2000);
            entity.HasIndex(x => x.Order);
            entity.HasOne(x => x.Unit)
                  .WithMany(u => u.Lessons)
                  .HasForeignKey(x => x.UnitId)
                  .OnDelete(DeleteBehavior.Cascade);
        });

        builder.Entity<LessonContent>(entity =>
        {
            entity.Property(x => x.Title).IsRequired().HasMaxLength(200);
            entity.Property(x => x.ContentType).IsRequired().HasMaxLength(50);
            entity.HasIndex(x => x.Order);
            entity.HasOne(x => x.Lesson)
                  .WithMany(l => l.LessonContents)
                  .HasForeignKey(x => x.LessonId)
                  .OnDelete(DeleteBehavior.Cascade);
        });

        builder.Entity<UserLesson>(entity =>
        {
            entity.HasKey(ul => new { ul.UserId, ul.LessonId });
            entity.HasOne(ul => ul.User)
                  .WithMany()
                  .HasForeignKey(ul => ul.UserId)
                  .OnDelete(DeleteBehavior.Cascade);
            entity.HasOne(ul => ul.Lesson)
                  .WithMany()
                  .HasForeignKey(ul => ul.LessonId)
                  .OnDelete(DeleteBehavior.Cascade);
        });

        builder.Entity<Quiz>(entity =>
        {
            entity.Property(x => x.Title).IsRequired().HasMaxLength(200);
            entity.Property(x => x.Description).HasMaxLength(2000);
            entity.HasOne(x => x.Lesson)
                  .WithMany()
                  .HasForeignKey(x => x.LessonId)
                  .OnDelete(DeleteBehavior.Cascade);
        });

        builder.Entity<Question>(entity =>
        {
            entity.Property(x => x.QuestionText).IsRequired().HasMaxLength(1000);
            entity.Property(x => x.OptionsJson).IsRequired();
            entity.HasOne(x => x.Quiz)
                  .WithMany(q => q.Questions)
                  .HasForeignKey(x => x.QuizId)
                  .OnDelete(DeleteBehavior.Cascade);
        });

        builder.Entity<QuizAttempt>(entity =>
        {
            entity.HasOne(x => x.Quiz)
                  .WithMany()
                  .HasForeignKey(x => x.QuizId)
                  .OnDelete(DeleteBehavior.Cascade);
            entity.HasOne(x => x.Student)
                  .WithMany()
                  .HasForeignKey(x => x.StudentId)
                  .OnDelete(DeleteBehavior.Cascade);
        });

        builder.Entity<StudentAnswer>(entity =>
        {
            entity.HasOne(x => x.Attempt)
                  .WithMany(a => a.Answers)
                  .HasForeignKey(x => x.AttemptId)
                  .OnDelete(DeleteBehavior.Cascade);
            entity.HasOne(x => x.Question)
                  .WithMany()
                  .HasForeignKey(x => x.QuestionId)
                  .OnDelete(DeleteBehavior.NoAction);
        });

        builder.Entity<StudentProgress>(entity =>
        {
            entity.HasOne(sp => sp.Student)
                  .WithMany()
                  .HasForeignKey(sp => sp.StudentId)
                  .OnDelete(DeleteBehavior.Cascade);
            entity.HasOne(sp => sp.Unit)
                  .WithMany()
                  .HasForeignKey(sp => sp.UnitId)
                  .OnDelete(DeleteBehavior.Cascade);
            entity.HasIndex(sp => new { sp.StudentId, sp.UnitId }).IsUnique();
        });

        builder.Entity<LearningActivity>(entity =>
        {
            entity.HasOne(la => la.Student)
                  .WithMany()
                  .HasForeignKey(la => la.StudentId)
                  .OnDelete(DeleteBehavior.Cascade);
            entity.Property(la => la.ActivityType).HasMaxLength(100);
            entity.Property(la => la.EntityName).HasMaxLength(200);
            entity.HasIndex(la => la.CreatedAt);
        });
        builder.Entity<Certificate>(entity =>
        {
            entity.HasOne(c => c.Student)
                  .WithMany()
                  .HasForeignKey(c => c.StudentId)
                  .OnDelete(DeleteBehavior.Cascade);
            entity.HasOne(c => c.Unit)
                  .WithMany()
                  .HasForeignKey(c => c.UnitId)
                  .OnDelete(DeleteBehavior.Cascade);
            entity.Property(c => c.Title).IsRequired().HasMaxLength(200);
            entity.HasIndex(c => new { c.StudentId, c.UnitId }).IsUnique();
        });

        builder.Entity<Notification>(entity =>
        {
            entity.HasOne(n => n.Recipient)
                  .WithMany()
                  .HasForeignKey(n => n.RecipientId)
                  .OnDelete(DeleteBehavior.Cascade);
            entity.Property(n => n.Title).IsRequired().HasMaxLength(200);
            entity.Property(n => n.Message).IsRequired().HasMaxLength(2000);
            entity.Property(n => n.Type).IsRequired().HasMaxLength(50);
            entity.HasIndex(n => n.CreatedAt);
            entity.HasIndex(n => n.IsRead);
        });

        builder.Entity<OralTest>(entity =>
        {
            entity.Property(x => x.VerseText).IsRequired().HasMaxLength(2000);
            entity.Property(x => x.SuraName).IsRequired().HasMaxLength(100);
            entity.Property(x => x.ReferenceAudioUrl).HasMaxLength(500);
            entity.HasOne(x => x.Lesson)
                  .WithMany()
                  .HasForeignKey(x => x.LessonId)
                  .OnDelete(DeleteBehavior.Cascade);
            entity.HasIndex(x => x.LessonId);
        });

        builder.Entity<OralTestAttempt>(entity =>
        {
            entity.HasOne(x => x.OralTest)
                  .WithMany()
                  .HasForeignKey(x => x.OralTestId)
                  .OnDelete(DeleteBehavior.Cascade);
            entity.HasOne(x => x.Student)
                  .WithMany()
                  .HasForeignKey(x => x.StudentId)
                  .OnDelete(DeleteBehavior.Cascade);
            entity.Property(x => x.AudioFilePath).IsRequired().HasMaxLength(500);
            entity.Property(x => x.Feedback).HasMaxLength(1000);
            entity.HasIndex(x => x.CreatedAt);
        });
        builder.Entity<OralSegmentTemplate>(entity =>
        {
            entity.HasIndex(x => new { x.OralTestId, x.SegmentIndex });
            entity.Property(x => x.Note).HasMaxLength(500);
            entity.Property(x => x.AudioFilePath).IsRequired().HasMaxLength(500);
        });
    }
    public DbSet<Unit> Units { get; set; } = default!;
    public DbSet<Lesson> Lessons { get; set; } = default!;
    public DbSet<LessonContent> LessonContents { get; set; } = default!;
    public DbSet<UserLesson> UserLessons { get; set; } = default!;
    public DbSet<Quiz> Quizzes { get; set; } = default!;
    public DbSet<Question> Questions { get; set; } = default!;
    public DbSet<QuizAttempt> QuizAttempts { get; set; } = default!;
    public DbSet<StudentAnswer> StudentAnswers { get; set; } = default!;
    public DbSet<StudentProgress> StudentProgress { get; set; } = default!;
    public DbSet<LearningActivity> LearningActivities { get; set; } = default!;
    public DbSet<Certificate> Certificates { get; set; } = default!;
    public DbSet<Notification> Notifications { get; set; } = default!;
    public DbSet<OralTest> OralTests { get; set; } = default!;
    public DbSet<OralTestAttempt> OralTestAttempts { get; set; } = default!;
    public DbSet<OralSegmentTemplate> OralSegmentTemplates { get; set; } = default!;
}
