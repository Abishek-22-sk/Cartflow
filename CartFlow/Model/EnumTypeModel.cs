using System.ComponentModel.DataAnnotations;

namespace CartFlow.Model
{
    public class EnumTypeModel
    {
        [Key]
        public long EnumTypeId { get; set; }

        public string? Description { get; set; }

        public string EnumTypeName { get; set; }

        public long EnumGroupTypeId { get; set; }

        public EnumGroupTypeModel EnumGroupType { get; set; } = null!;
    }
}
