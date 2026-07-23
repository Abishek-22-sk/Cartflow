using CartFlow.Model;
using CartFlow.Model.ErrorReturnModel;
using CartFlow.Repository;
using Microsoft.EntityFrameworkCore;

namespace CartFlow.Service
{

    public class UserService
    {
        private readonly UserRepository _repository;
        private readonly ApplicationDbContext _context;
        public UserService(UserRepository userRepository, ApplicationDbContext context)
        {
            this._repository = userRepository;
            this._context = context;
        }

        public async Task<ReturnModel<UserModel>> CreateUserAsync(UserModel user)
        {
            if (user == null)
            {
                return new ReturnModel<UserModel> { Message = "Unable to get user " };
            }

            using (var transaction = await _context.Database.BeginTransactionAsync())
            {
                try
                {
                    user.CreatedDate = DateTime.UtcNow;
                    var item = await _repository.CreateUserAsync(user);
                    if (item == null)
                    {
                        return new ReturnModel<UserModel> { Message = "Unable to create user " };
                    }

                    await transaction.CommitAsync();
                    return new ReturnModel<UserModel> { Message = "User created successfully", Value = item };
                }
                catch (Exception ex)
                {

                    await transaction.RollbackAsync();
                    return new ReturnModel<UserModel> { Message = "Error creating user" };
                }
            }
        }

        public async Task<ReturnModel<UserModel>> GetUserByIdAsync(long userId)
        {
            if (userId <= 0)
            {
                return new ReturnModel<UserModel> { Message = "Invalid user ID" };
            }

            try
            {
                var item = await _repository.GetUserByIdAsync(userId);
                if (item == null)
                {
                    return new ReturnModel<UserModel> { Message = "User not found" };
                }
                return new ReturnModel<UserModel> {Value = item };
            }
            catch (Exception ex)
            {
                return new ReturnModel<UserModel> { Message = "Error retrieving user" };
            }
        }
    }
}
