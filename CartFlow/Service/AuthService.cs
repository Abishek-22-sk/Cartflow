using CartFlow.Model;
using CartFlow.Model.ErrorReturnModel;
using CartFlow.Repository;

namespace CartFlow.Service
{
    public class AuthService
    {
        private readonly UserRepository userRepository;
        public AuthService(UserRepository userRepository)
        {
            this.userRepository = userRepository;
        }

        public Task<ReturnModel<Login>>LoginAsync(Login login) 
        { 

        }
    }
}
