namespace CartFlow.Model.ErrorReturnModel
{
    public class ReturnModel<T>
    {
        public string Message { get; set; }

        public Exception Exception { get; set; }

        public T Value { get; set; }
    }
}
