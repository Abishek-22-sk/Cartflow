namespace CartFlow.Model.ErrorReturnModel
{
    public class ReturnModel<T>
    {
        public string Message { get; set; }

        public T Value { get; set; }
    }
}
