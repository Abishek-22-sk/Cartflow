using CartFlow.Model;
using CartFlow.Service;
using Microsoft.AspNetCore.Mvc;

namespace CartFlow.Controllers
{
    [Route("api/Controller")]
    public class UserController : ControllerBase
    {
        private readonly UserService userService;

        public UserController(UserService userService)
        {
            this.userService = userService;
        }

        [Route("CreateUser")]
        [HttpPost]
        public async Task<ActionResult<UserModel>> CreateUser(UserModel user)
        {
            await userService.CreateUserAsync(user);
            return Ok(user);
        }

        [Route("UpdateUser")]
        [HttpPost]
        public async Task<ActionResult<UserModel>> UpdateUser(UserModel user)
        {
            await userService.UpdateUserAsync(user);
            return Ok(user);
        }

        [Route("GetUser")]
        [HttpGet]
        public async Task<ActionResult<UserModel>> GetUserById(long userId)
        {
            var user = await userService.GetUserByIdAsync(userId);
            if (user == null)
            {
                return NotFound();
            }
            return Ok(user);
        }
    }
}
