using CartFlow.Model;
using CartFlow.Model.ErrorReturnModel;
using CartFlow.Repository;
using Microsoft.AspNetCore.Identity;
using Microsoft.IdentityModel.Tokens;
using System.IdentityModel.Tokens.Jwt;
using System.Security.Claims;
using System.Text;

namespace CartFlow.Service
{
    public class AuthService
    {
        private readonly UserRepository userRepository;

        private readonly IConfiguration configuration;
        public AuthService(UserRepository userRepository, IConfiguration configuration)
        {
            this.userRepository = userRepository;
            this.configuration = configuration;
        }

        public async Task<ReturnModel<Login>> LoginAsync(Login login)
        {
            var user = await userRepository.GetUserByEmailAsync(login.Email);
            if (user == null)
            {
                return new ReturnModel<Login> { Message = "Unable to get user " };
            }
            var hasher = new PasswordHasher<Login>();

            var result = hasher.VerifyHashedPassword(null, user.PassWord, login.Password);
            if(result != PasswordVerificationResult.Success)
            {
                return new ReturnModel<Login> { Message = "Incorrect password" };
            }
            var token = GenerateToken(user);
            return new ReturnModel<Login>
            {
                Value = new Login
                {
                    Token = token
                }
            };

        }


        #region Helper method 

        private string GenerateToken(UserModel user)
        {
            var claims = new List<Claim>
                    {
                        new Claim(ClaimTypes.NameIdentifier, user.UserId.ToString()),
                        new Claim(ClaimTypes.Email, user.Email),
                        new Claim(ClaimTypes.Name, user.FirstName)
                    };
            var jwtSettings = configuration.GetSection("Jwt");
            var key = new SymmetricSecurityKey(
                Encoding.UTF8.GetBytes(jwtSettings["Key"]!)
            );

            var credentials = new SigningCredentials(
                key,
                SecurityAlgorithms.HmacSha256
            );

            var token = new JwtSecurityToken(
                issuer: jwtSettings["Issuer"],
                audience: jwtSettings["Audience"],
                claims: claims,
                expires: DateTime.UtcNow.AddMinutes(60),
                signingCredentials: credentials
            );

            return new JwtSecurityTokenHandler()
                .WriteToken(token);
        }
        #endregion
    }
}
