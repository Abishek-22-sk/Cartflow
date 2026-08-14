using CartFlow.Model;
using CartFlow.Service;
using Microsoft.AspNetCore.Mvc;

namespace CartFlow.Controllers
{
    [ApiController]
    [Route("api/controller")]
    public class AuthController: ControllerBase
    {
        private readonly IConfiguration configuration;
        private readonly AuthService authService;

        public AuthController(IConfiguration configuration, AuthService authService)
        {
            this.configuration = configuration;
            this.authService = authService;
        }

        //public Task<ActionResult<Login>> Login(Login model)
        //{
        //    authService.
        //}
    }
}
