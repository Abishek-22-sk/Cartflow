using System.ComponentModel.DataAnnotations;
using CartFlow.Enums;

namespace CartFlow.Model
{
    public class UserModel
    {
        [Key]
        public long UserId { get; set; }

        public string FirstName { get; set; }

        public string LastName { get; set; }

        public string Email { get; set; }

        public string PhoneNumber { get; set; }

        public bool IsDeleted { get; set; }

        public PredefinedUserTypes UsertTypes { get; set; }

        public bool IsActive { get; set; }

        public DateTime? CreatedDate { get; set; }
    }
}
