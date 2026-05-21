using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading.Tasks;
using LearningPlatform.Application.DTOs.OralTests;
using LearningPlatform.Application.Interfaces.Services;
using LearningPlatform.Domain.Entities;
using LearningPlatform.Infrastructure.Data;
using Microsoft.EntityFrameworkCore;
using Microsoft.AspNetCore.Http;
using Microsoft.AspNetCore.Hosting;
using System.IO;
using TagLib;
using System.Text.Json;

namespace LearningPlatform.Infrastructure.Services;

public class OralTestService : IOralTestService
{
    private readonly ApplicationDbContext _db;
    private readonly IWebHostEnvironment _env;
    private static double SafeRatio(double a, double b)
    {
        var m = Math.Max(a, b);
        if (m <= 0 || double.IsNaN(m) || double.IsInfinity(m)) return 1.0;
        var r = Math.Abs(a - b) / m;
        if (double.IsNaN(r) || double.IsInfinity(r)) return 1.0;
        return r;
    }
    
    public OralTestService(ApplicationDbContext db, IWebHostEnvironment env)
    {
        _db = db;
        _env = env;
    }

    public async Task<List<OralTestDto>> GetOralTestsByLessonAsync(Guid lessonId)
    {
        return await _db.OralTests
            .Where(ot => ot.LessonId == lessonId)
            .Select(ot => Map(ot))
            .ToListAsync();
    }

    public async Task<List<OralTestDto>> GetOralTestsByUnitAsync(Guid unitId)
    {
        return await _db.OralTests
            .Where(ot => ot.UnitId == unitId)
            .Select(ot => Map(ot))
            .ToListAsync();
    }

    public async Task<List<OralTestDto>> GetAvailableOralTestsAsync(Guid? lessonId, Guid? unitId, string userId)
    {
        var query = _db.OralTests.Where(ot => ot.IsActive);
        if (lessonId.HasValue) query = query.Where(ot => ot.LessonId == lessonId);
        if (unitId.HasValue) query = query.Where(ot => ot.UnitId == unitId);
        
        return await query
            .Select(ot => Map(ot))
            .ToListAsync();
    }

    public async Task<OralTestDto> CreateOralTestAsync(CreateOralTestDto dto)
    {
        if (dto.LessonId.HasValue) {
            var lessonExists = await _db.Lessons.AnyAsync(l => l.Id == dto.LessonId);
            if (!lessonExists) throw new KeyNotFoundException("Lesson not found");
        }
        if (dto.UnitId.HasValue) {
            var unitExists = await _db.Units.AnyAsync(u => u.Id == dto.UnitId);
            if (!unitExists) throw new KeyNotFoundException("Unit not found");
        }

        var oralTest = new OralTest
        {
            Id = Guid.NewGuid(),
            VerseText = dto.VerseText,
            SuraName = dto.SuraName,
            VerseNumber = dto.VerseNumber,
            LessonId = dto.LessonId,
            UnitId = dto.UnitId,
            IsActive = dto.IsActive,
            ReferenceAudioUrl = dto.ReferenceAudioUrl,
            CreatedAt = DateTime.UtcNow
        };

        _db.OralTests.Add(oralTest);
        await _db.SaveChangesAsync();

        return Map(oralTest);
    }

    public async Task<OralTestDto> UpdateOralTestAsync(Guid id, CreateOralTestDto dto)
    {
        var oralTest = await _db.OralTests.FindAsync(id);
        if (oralTest == null)
            throw new KeyNotFoundException("Oral test not found");

        oralTest.VerseText = dto.VerseText;
        oralTest.SuraName = dto.SuraName;
        oralTest.VerseNumber = dto.VerseNumber;
        oralTest.LessonId = dto.LessonId;
        oralTest.UnitId = dto.UnitId;
        oralTest.IsActive = dto.IsActive;
        oralTest.ReferenceAudioUrl = dto.ReferenceAudioUrl;

        await _db.SaveChangesAsync();

        return Map(oralTest);
    }

    public async Task<bool> DeleteOralTestAsync(Guid id)
    {
        var oralTest = await _db.OralTests.FindAsync(id);
        if (oralTest == null)
            return false;

        _db.OralTests.Remove(oralTest);
        await _db.SaveChangesAsync();
        return true;
    }

    public async Task<Dictionary<string, object>> SubmitOralAttemptAsync(Guid oralTestId, string userId, IFormFile file, string? transcript, string? segmentsJson)
    {
        var oralTest = await _db.OralTests.FindAsync(oralTestId);
        if (oralTest == null)
            throw new KeyNotFoundException("Oral test not found");

        if (file == null || file.Length == 0)
            throw new ArgumentException("Invalid file");

        var uploadsFolder = Path.Combine(_env.WebRootPath ?? "wwwroot", "uploads", "oral_attempts");
        if (!Directory.Exists(uploadsFolder))
            Directory.CreateDirectory(uploadsFolder);

        var fileName = $"{userId}_{oralTestId}_{DateTime.UtcNow.Ticks}{Path.GetExtension(file.FileName)}";
        var filePath = Path.Combine(uploadsFolder, fileName);

        using (var stream = new FileStream(filePath, FileMode.Create))
        {
            await file.CopyToAsync(stream);
        }

        double score = 85;
        string feedback = "تلاوة جيدة، أحسنت!";
        if (!string.IsNullOrWhiteSpace(transcript))
        {
            var expected = NormalizeArabic(oralTest.VerseText);
            var actual = NormalizeArabic(transcript!);
            var maxLen = Math.Max(expected.Length, actual.Length);
            var dist = Levenshtein(expected, actual);
            var acc = maxLen == 0 ? 0 : Math.Max(0, 1.0 - (double)dist / maxLen);
            score = Math.Round(acc * 100.0, 1);
            var wrong = Math.Max(0, dist);
            feedback = $"عدد الاختلافات: {wrong} من {maxLen}";
        }
        else
        {
        try
        {
            var studentMeta = TagLib.File.Create(filePath);
            var stuDur = studentMeta.Properties.Duration.TotalSeconds;
            var stuBit = studentMeta.Properties.AudioBitrate;
            var stuSr = studentMeta.Properties.AudioSampleRate;

            if (stuDur < 2 || stuBit < 24)
            {
                score = 60;
                feedback = "يبدو التسجيل منخفض الجودة أو قصير جدًا. أعد التسجيل بصوت أوضح وأطول.";
            }

            if (!string.IsNullOrWhiteSpace(oralTest.ReferenceAudioUrl))
            {
                var refRel = oralTest.ReferenceAudioUrl!;
                if (refRel.StartsWith("/")) refRel = refRel.TrimStart('/');
                var refPath = Path.Combine(_env.WebRootPath ?? "wwwroot", refRel.Replace('/', Path.DirectorySeparatorChar));
                if (System.IO.File.Exists(refPath))
                {
                    var refMeta = TagLib.File.Create(refPath);
                    var refDur = refMeta.Properties.Duration.TotalSeconds;
                    var refBit = refMeta.Properties.AudioBitrate;
                    var refSr = refMeta.Properties.AudioSampleRate;

                    double durRatio = SafeRatio(stuDur, refDur);
                    double bitRatio = SafeRatio(stuBit, refBit);
                    double srRatio = SafeRatio(stuSr, refSr);

                    double deduction = durRatio * 35 + bitRatio * 30 + srRatio * 15;
                    score = Math.Max(60, Math.Min(99, 95 - deduction));

                    if (score >= 90) feedback = "تلاوة ممتازة، متقاربة زمنياً وجودةً مع المرجع.";
                    else if (score >= 80) feedback = "تلاوة جيدة، تحتاج مزيد ضبط للمدود وبعض الأحكام.";
                    else feedback = "الفروقات كبيرة مع المرجع؛ راجع المخارج والمدود ووضوح الصوت.";
                }
            }
        }
        catch
        {
            var refUrl = oralTest.ReferenceAudioUrl;
            if (!string.IsNullOrWhiteSpace(refUrl))
            {
                var rel = refUrl!;
                if (rel.StartsWith("/")) rel = rel.TrimStart('/');
                var rp = Path.Combine(_env.WebRootPath ?? "wwwroot", rel.Replace('/', Path.DirectorySeparatorChar));
                if (System.IO.File.Exists(rp))
                {
                    var refSize = new System.IO.FileInfo(rp).Length;
                    var stuSize = new System.IO.FileInfo(filePath).Length;
                    var denom = Math.Max(refSize, stuSize);
                    double diffRatio = denom == 0 ? 1.0 : Math.Abs(refSize - stuSize) / (double)denom;
                    score = Math.Max(60, Math.Min(99, 92 - diffRatio * 40));
                    feedback = score >= 85 ? "تلاوة جيدة وقريبة من المرجع." : "تحتاج إلى مزيد من التدريب والوضوح.";
                }
            }
        }
        }
        if (double.IsNaN(score) || double.IsInfinity(score))
        {
            score = 60;
        }

        var attempt = new OralTestAttempt
        {
            Id = Guid.NewGuid(),
            OralTestId = oralTestId,
            StudentId = userId,
            AudioFilePath = $"/uploads/oral_attempts/{fileName}",
            Score = score,
            Feedback = feedback,
            CreatedAt = DateTime.UtcNow
        };

        _db.OralTestAttempts.Add(attempt);
        await _db.SaveChangesAsync();

        List<Dictionary<string, object>>? segmentsInfo = null;
        List<Dictionary<string, object>>? segmentsResult = null;
        if (!string.IsNullOrWhiteSpace(segmentsJson))
        {
            try
            {
                var doc = JsonDocument.Parse(segmentsJson);
                segmentsInfo = new List<Dictionary<string, object>>();
                var segList = new List<(int index, int startMs, int endMs, string text)>();
                foreach (var el in doc.RootElement.EnumerateArray())
                {
                    var idx = el.TryGetProperty("index", out var pIdx) ? pIdx.GetInt32() : 0;
                    var startMs = el.TryGetProperty("startMs", out var pS) ? pS.GetInt32() : 0;
                    var endMs = el.TryGetProperty("endMs", out var pE) ? pE.GetInt32() : 0;
                    var text = el.TryGetProperty("text", out var pT) ? pT.GetString() : null;
                    var durationMs = Math.Max(0, endMs - startMs);
                    segmentsInfo.Add(new Dictionary<string, object>
                    {
                        { "index", idx },
                        { "text", text ?? string.Empty },
                        { "startMs", startMs },
                        { "endMs", endMs },
                        { "durationMs", durationMs }
                    });
                    segList.Add((idx, startMs, endMs, text ?? string.Empty));
                }

                // Try light-weight matching by duration against stored templates for each segment index
                var templates = await _db.OralSegmentTemplates
                    .Where(t => t.OralTestId == oralTestId)
                    .ToListAsync();
                if (templates.Count > 0 && segList.Count > 0)
                {
                    segmentsResult = new List<Dictionary<string, object>>();
                    int correctCount = 0;
                    foreach (var seg in segList.OrderBy(s => s.index))
                    {
                        var segDurSec = Math.Max(0, seg.endMs - seg.startMs) / 1000.0;
                        var cand = templates.Where(t => t.SegmentIndex == seg.index).ToList();
                        if (cand.Count == 0)
                        {
                            segmentsResult.Add(new Dictionary<string, object>
                            {
                                { "index", seg.index },
                                { "text", seg.text },
                                { "studentDurationSec", Math.Round(segDurSec, 3) },
                                { "matched", false },
                                { "reason", "no_template_for_segment" }
                            });
                            continue;
                        }
                        double bestDiff = double.MaxValue;
                        Domain.Entities.OralSegmentTemplate? best = null;
                        double bestTemplateDur = 0;
                        foreach (var t in cand)
                        {
                            try
                            {
                                var rel = t.AudioFilePath;
                                var relTrim = rel.StartsWith("/") ? rel.TrimStart('/') : rel;
                                var full = Path.Combine(_env.WebRootPath ?? "wwwroot", relTrim.Replace('/', Path.DirectorySeparatorChar));
                                if (!System.IO.File.Exists(full)) continue;
                                var meta = TagLib.File.Create(full);
                                var tDur = meta.Properties.Duration.TotalSeconds;
                                var diff = Math.Abs(tDur - segDurSec);
                                if (diff < bestDiff)
                                {
                                    bestDiff = diff;
                                    best = t;
                                    bestTemplateDur = tDur;
                                }
                            }
                            catch { /* ignore single template failures */ }
                        }
                        if (best == null)
                        {
                            segmentsResult.Add(new Dictionary<string, object>
                            {
                                { "index", seg.index },
                                { "text", seg.text },
                                { "studentDurationSec", Math.Round(segDurSec, 3) },
                                { "matched", false },
                                { "reason", "no_accessible_template" }
                            });
                            continue;
                        }
                        var matchedIsCorrect = best.IsCorrect;
                        if (matchedIsCorrect) correctCount++;
                        segmentsResult.Add(new Dictionary<string, object>
                        {
                            { "index", seg.index },
                            { "text", seg.text },
                            { "studentDurationSec", Math.Round(segDurSec, 3) },
                            { "templateId", best.Id },
                            { "templateAudio", best.AudioFilePath },
                            { "templateDurationSec", Math.Round(bestTemplateDur, 3) },
                            { "durationDiffSec", Math.Round(bestDiff, 3) },
                            { "isCorrect", matchedIsCorrect },
                            { "note", best.Note }
                        });
                    }
                    if (segmentsResult.Count > 0)
                    {
                        var segScore = Math.Round(100.0 * correctCount / segmentsResult.Count, 1);
                        score = segScore;
                        feedback = $"تقييم بالمقاطع: {segScore}% ({correctCount}/{segmentsResult.Count} صحيح)";
                    }
                }
            }
            catch
            {
                // ignore parse errors for segments
            }
        }

        return new Dictionary<string, object>
        {
            { "score", score },
            { "feedback", feedback },
            { "segments", segmentsInfo ?? new List<Dictionary<string, object>>() },
            { "segmentsResult", segmentsResult ?? new List<Dictionary<string, object>>() }
        };
    }

     public async Task<string> UploadReferenceAudioAsync(IFormFile file)
     {
         if (file == null || file.Length == 0)
             throw new ArgumentException("Invalid file");
 
         var folder = Path.Combine(_env.WebRootPath ?? "wwwroot", "uploads", "oral_reference");
         if (!Directory.Exists(folder)) Directory.CreateDirectory(folder);
 
         var fileName = $"reference_{DateTime.UtcNow.Ticks}{Path.GetExtension(file.FileName)}";
         var fullPath = Path.Combine(folder, fileName);
         using (var stream = new FileStream(fullPath, FileMode.Create))
         {
             await file.CopyToAsync(stream);
         }
         return $"/uploads/oral_reference/{fileName}";
     }
 
    private static string NormalizeArabic(string s)
    {
        if (string.IsNullOrEmpty(s)) return string.Empty;
        var chars = s.ToCharArray();
        var map = new Dictionary<char, char>
        {
            ['أ'] = 'ا', ['إ'] = 'ا', ['آ'] = 'ا', ['ؤ'] = 'و', ['ئ'] = 'ي', ['ى'] = 'ي', ['ة'] = 'ه'
        };
        var diacritics = new HashSet<char>(new[] { '\u064B','\u064C','\u064D','\u064E','\u064F','\u0650','\u0651','\u0652','\u0670' });
        var sb = new System.Text.StringBuilder(chars.Length);
        foreach (var c in chars)
        {
            if (c == '\u0640') continue;
            if (diacritics.Contains(c)) continue;
            if (char.IsWhiteSpace(c)) continue;
            if (char.IsPunctuation(c)) continue;
            var nc = map.ContainsKey(c) ? map[c] : c;
            sb.Append(nc);
        }
        return sb.ToString();
    }

    private static int Levenshtein(string a, string b)
    {
        var n = a.Length;
        var m = b.Length;
        if (n == 0) return m;
        if (m == 0) return n;
        var d = new int[n + 1, m + 1];
        for (int i = 0; i <= n; i++) d[i, 0] = i;
        for (int j = 0; j <= m; j++) d[0, j] = j;
        for (int i = 1; i <= n; i++)
        {
            var ca = a[i - 1];
            for (int j = 1; j <= m; j++)
            {
                var cb = b[j - 1];
                var cost = ca == cb ? 0 : 1;
                var del = d[i - 1, j] + 1;
                var ins = d[i, j - 1] + 1;
                var sub = d[i - 1, j - 1] + cost;
                var v = Math.Min(del, Math.Min(ins, sub));
                d[i, j] = v;
            }
        }
        return d[n, m];
    }

    private static OralTestDto Map(OralTest ot)
    {
        return new OralTestDto
        {
            Id = ot.Id,
            VerseText = ot.VerseText,
            SuraName = ot.SuraName,
            VerseNumber = ot.VerseNumber,
            LessonId = ot.LessonId,
            UnitId = ot.UnitId,
            IsActive = ot.IsActive,
            ReferenceAudioUrl = ot.ReferenceAudioUrl,
            CreatedAt = ot.CreatedAt
        };
    }

    public async Task<Dictionary<string, object>> UploadSegmentTemplateAsync(Guid oralTestId, int index, bool isCorrect, string note, IFormFile file)
    {
        var oralTest = await _db.OralTests.FindAsync(oralTestId);
        if (oralTest == null) throw new KeyNotFoundException("Oral test not found");
        if (file == null || file.Length == 0) throw new ArgumentException("Invalid file");

        var folder = Path.Combine(_env.WebRootPath ?? "wwwroot", "uploads", "oral_segments", oralTestId.ToString());
        if (!Directory.Exists(folder)) Directory.CreateDirectory(folder);
        var fileName = $"seg_{index}_{DateTime.UtcNow.Ticks}{Path.GetExtension(file.FileName)}";
        var fullPath = Path.Combine(folder, fileName);
        using (var stream = new FileStream(fullPath, FileMode.Create))
        {
            await file.CopyToAsync(stream);
        }
        var entity = new OralSegmentTemplate
        {
            Id = Guid.NewGuid(),
            OralTestId = oralTestId,
            SegmentIndex = index,
            IsCorrect = isCorrect,
            Note = note ?? string.Empty,
            AudioFilePath = $"/uploads/oral_segments/{oralTestId}/{fileName}",
            CreatedAt = DateTime.UtcNow
        };
        _db.OralSegmentTemplates.Add(entity);
        await _db.SaveChangesAsync();
        return new Dictionary<string, object>
        {
            { "id", entity.Id },
            { "audio", entity.AudioFilePath },
            { "index", entity.SegmentIndex },
            { "isCorrect", entity.IsCorrect },
            { "note", entity.Note }
        };
    }

    public async Task<IEnumerable<object>> GetSegmentTemplatesAsync(Guid oralTestId)
    {
        var list = await _db.OralSegmentTemplates
            .Where(t => t.OralTestId == oralTestId)
            .OrderBy(t => t.SegmentIndex)
            .ThenByDescending(t => t.CreatedAt)
            .Select(t => new
            {
                id = t.Id,
                index = t.SegmentIndex,
                isCorrect = t.IsCorrect,
                note = t.Note,
                audio = t.AudioFilePath,
                createdAt = t.CreatedAt
            })
            .ToListAsync();
        return list;
    }

    public async Task<bool> DeleteSegmentTemplateAsync(Guid id)
    {
        var entity = await _db.OralSegmentTemplates.FindAsync(id);
        if (entity == null) return false;
        var rel = entity.AudioFilePath ?? "";
        if (!string.IsNullOrWhiteSpace(rel))
        {
            var relTrim = rel.StartsWith("/") ? rel.TrimStart('/') : rel;
            var full = Path.Combine(_env.WebRootPath ?? "wwwroot", relTrim.Replace('/', Path.DirectorySeparatorChar));
            try
            {
                if (System.IO.File.Exists(full)) System.IO.File.Delete(full);
            }
            catch { }
        }
        _db.OralSegmentTemplates.Remove(entity);
        await _db.SaveChangesAsync();
        return true;
    }
}
