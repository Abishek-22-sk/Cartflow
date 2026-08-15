using CartFlow.Model;
using CartFlow.Model.commonModel;
using System.Text.RegularExpressions;
using CartFlow.Model.ErrorReturnModel;
using CartFlow.Repository;
using Microsoft.IdentityModel.Tokens;
using Microsoft.AspNetCore.Identity;

namespace CartFlow.Service
{

    public class UserService
    {
        private readonly UserRepository userRepository;
        private readonly ApplicationDbContext _context;
        private readonly CommonRegex commonRegex;
        public UserService(UserRepository userRepository,
               ApplicationDbContext context,
               CommonRegex commonRegex)
        {
            this.userRepository = userRepository;
            this._context = context;
            this.commonRegex = commonRegex;
        }

        public async Task<ReturnModel<UserModel>> CreateUserAsync(UserModel user)
        {
            if (user == null)
            {
                return new ReturnModel<UserModel> { Message = "Unable to get user " };
            }

            var validation = await IsUserModelValidAsync(user, isCreate: true);
            if (validation != null)
            {
                throw new Exception($"{validation.Message}");
            }

            using (var transaction = await _context.Database.BeginTransactionAsync())
            {
                try
                {
                    user.CreatedDate = DateTime.UtcNow;
                    if(!user.PassWord.IsNullOrEmpty())
                    {
                        return new ReturnModel<UserModel> { Message = "Password Shouldn't be empty" };
                    }
                    user.PassWord = PasswordHasing(user.PassWord);
                    var item = await userRepository.CreateUserAsync(user);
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
                    return new ReturnModel<UserModel> {Exception = ex, Message = "Error creating user" };
                }
            }
        }

        public async Task<ReturnModel<UserModel>> UpdateUserAsync(UserModel user)
        {
            if (user == null)
            {
                return new ReturnModel<UserModel> { Message = "Unable to get user " };
            }

            var validation = await IsUserModelValidAsync(user, isCreate: false);
            if (validation != null)
            {
                throw new Exception($"{validation.Message}");
            }
            using (var transaction = await _context.Database.BeginTransactionAsync())
            {
                try
                {
                    var existingUser = await userRepository.GetUserByIdAsync(user.UserId);
                    if (existingUser == null)
                    {
                        return new ReturnModel<UserModel> { Message = "User not found" };
                    }
                    var item = await userRepository.UpdateUserAsync(user);
                    if (item == null)
                    {
                        return new ReturnModel<UserModel> { Message = "Unable to update user " };
                    }

                    await transaction.CommitAsync();
                    return new ReturnModel<UserModel> { Message = "User updated successfully", Value = item };
                }
                catch (Exception ex)
                {

                    await transaction.RollbackAsync();
                    return new ReturnModel<UserModel> {Exception = ex, Message = "Error updating user" };
                }
            }
        }

        public async Task<ReturnModel<UserModel>> IsUserModelValidAsync(UserModel user, bool isCreate)
        {
            if (isCreate)
            {
                if(user.UserId > 0)
                {
                    return new ReturnModel<UserModel> { Message = "userId must be empty" };
                }
            }

            else if (!isCreate)
            {
                if(user.UserId <= 0)
                {
                    return new ReturnModel<UserModel> { Message = "userId shouldn't be empty" };
                }
            }
            if (user.Email == null)
            {
                return new ReturnModel<UserModel> { Message = "Email Shouldn't be empty" };
            }

            if (!Regex.IsMatch(user.Email, commonRegex.email))
            {
                return new ReturnModel<UserModel> { Message = "Invalid email format" };
            }

            if (user.FirstName == null)
            {
                return new ReturnModel<UserModel> { Message = "User First name Shouldn't be empty" };
            }
            return null;
        }

        public async Task<ReturnModel<UserModel>> GetUserByIdAsync(long userId)
        {
            if (userId <= 0)
            {
                return new ReturnModel<UserModel> { Message = "Invalid user ID" };
            }

            try
            {
                var item = await userRepository.GetUserByIdAsync(userId);
                if (item == null)
                {
                    return new ReturnModel<UserModel> { Message = "User not found" };
                }
                return new ReturnModel<UserModel> {Value = item };
            }
            catch (Exception ex)
            {
                return new ReturnModel<UserModel> { Exception = ex, Message = "Error retrieving user" };
            }
        }

        #region Helper methods

        public static string PasswordHasing(string password)
        {
            var hasher = new PasswordHasher<string>();
            var result = hasher.HashPassword(null, password);
            return result;
        }
        #endregion
    }
}
