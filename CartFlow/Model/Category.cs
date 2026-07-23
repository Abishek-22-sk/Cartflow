using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;
using System.Text.Json.Serialization;

namespace CartFlow.Model
{
    public class CategoryModel
    {
        [Key]
        public long CategoryId { get; set; }

        public string CategoryName { get; set; }

        public long ProductId { get; set; }

        public ICollection<ProductModel> Products { get; set; }
    }
}
