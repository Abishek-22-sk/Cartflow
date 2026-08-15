using CartFlow.Model;
using Microsoft.EntityFrameworkCore;

namespace CartFlow.Repository
{
    public class UserRepository
    {
        private readonly ApplicationDbContext _context;
        public UserRepository(ApplicationDbContext context)
        {
            this._context = context;
        }

        public async Task<UserModel> CreateUserAsync(UserModel userModel)
        {
             _context.User.Add(userModel);
            var result = await _context.SaveChangesAsync();
            return userModel;
        }

        public async Task<UserModel> UpdateUserAsync(UserModel userModel)
        {
             _context.User.Update(userModel);
            var result = await _context.SaveChangesAsync();
            return userModel;
        }

        public async Task<UserModel> GetUserByIdAsync(long userId)
        {
            return await _context.User.FirstOrDefaultAsync(x =>x.UserId == userId && x.IsDeleted == false && x.IsActive == true);
        }

        public async Task<UserModel> GetUserByEmailAsync(string email)
        {
            return await _context.User.FirstOrDefaultAsync(x =>x.Email == email && x.IsDeleted == false && x.IsActive == true);
        }
    }
}
