using CartFlow.Model;
using System.ComponentModel.DataAnnotations;

namespace CartFlow
{
    public class EnumGroupTypeModel
    {
        [Key]
        public long EnumGroupTypeId { get; set; }

        public string EnumGroupTypeName { get; set; }

        public ICollection<EnumTypeModel> EnumTypes { get; set; } = new List<EnumTypeModel>();
    }
}