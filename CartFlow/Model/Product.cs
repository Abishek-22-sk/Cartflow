using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;
using CartFlow.Enums;

namespace CartFlow.Model
{
    public class ProductModel
    {
        [Key]
        public long ProductId { get; set; }

        public string ProductName { get; set; }

        public double Price { get; set; }

        public PredefinedCategoryTypes predefinedCategoryTypeId { get; set; }

        public long CategoryId { get; set; }

        [ForeignKey("CategoryId")]
        public CategoryModel Category { get; set; }
    }
}
