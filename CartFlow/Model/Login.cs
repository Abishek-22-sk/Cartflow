using System.ComponentModel.DataAnnotations;

namespace CartFlow.Model
{
    public class Login
    {
        [Required]
        [EmailAddress]
        public string Email { get; set; }

        [Required]
        public string Password { get; set; }

        public string Token { get; set; }
    }
}
