using CartFlow.Model;
using CartFlow.Service;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace CartFlow.Controllers
{
    [ApiController]
    [Route("api/controller")]
    public class AuthController: ControllerBase
    {
        private readonly AuthService authService;

        public AuthController(AuthService authService)
        {
            this.authService = authService;
        }

        [AllowAnonymous]
        [HttpPost("Login")]
        public async Task<ActionResult<Login>> Login([FromBody] Login model)
        {
            var result = await authService.LoginAsync(model);

            if (result.Value is null)
            {
                return Unauthorized(result);
            }

            return Ok(result.Value);
        }
    }
}
