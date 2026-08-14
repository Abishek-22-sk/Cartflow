using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;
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

        public string PassWord { get; set; }

        public bool IsDeleted { get; set; }

        public long PredefinedUserTypeId { get; set; }

        [ForeignKey("PredefinedUserTypeId")]
        public EnumTypeModel PredefinedUserTypes { get; set; }

        public bool IsActive { get; set; }
            
        public DateTime? CreatedDate { get; set; }
    }
}
