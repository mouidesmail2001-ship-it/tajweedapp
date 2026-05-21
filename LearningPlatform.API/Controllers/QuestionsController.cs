using System;
using System.Threading.Tasks;
using LearningPlatform.Application.DTOs.Quizzes;
using LearningPlatform.Application.Interfaces.Services;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace LearningPlatform.API.Controllers;

[ApiController]
[Route("api/[controller]")]
public class QuestionsController : ControllerBase
{
    private readonly IQuizService _service;
    public QuestionsController(IQuizService service) { _service = service; }

    [HttpGet("{quizId}/list")]
    [Authorize(Roles = "Admin")]
    public async Task<IActionResult> Get(Guid quizId)
    {
        try
        {
            return Ok(await _service.GetQuestionsAsync(quizId));
        }
        catch (KeyNotFoundException)
        {
            return NotFound();
        }
        catch (InvalidOperationException ex)
        {
            return BadRequest(new { message = ex.Message });
        }
    }

    [HttpPost]
    [Authorize(Roles = "Admin")]
    public async Task<IActionResult> Create([FromBody] QuestionDto dto)
    {
        try
        {
            return Ok(await _service.CreateQuestionAsync(dto));
        }
        catch (KeyNotFoundException)
        {
            return NotFound();
        }
        catch (InvalidOperationException ex)
        {
            return BadRequest(new { message = ex.Message });
        }
    }

    [HttpPut("{id:guid}")]
    [Authorize(Roles = "Admin")]
    public async Task<IActionResult> Update(Guid id, [FromBody] QuestionDto dto)
    {
        dto = new QuestionDto
        {
            Id = id,
            QuizId = dto.QuizId,
            QuestionText = dto.QuestionText,
            Options = dto.Options,
            CorrectAnswerIndex = dto.CorrectAnswerIndex,
            Points = dto.Points
        };
        try
        {
            return Ok(await _service.UpdateQuestionAsync(id, dto));
        }
        catch (KeyNotFoundException)
        {
            return NotFound();
        }
        catch (InvalidOperationException ex)
        {
            return BadRequest(new { message = ex.Message });
        }
    }

    [HttpDelete("{id:guid}")]
    [Authorize(Roles = "Admin")]
    public async Task<IActionResult> Delete(Guid id)
    {
        try
        {
            return Ok(await _service.DeleteQuestionAsync(id));
        }
        catch (KeyNotFoundException)
        {
            return NotFound();
        }
        catch (InvalidOperationException ex)
        {
            return BadRequest(new { message = ex.Message });
        }
    }
}
