## Coding Standards
### Internal Project Consistency
- Always prefer well defined existing standards in a project over major refactors, unless the purpose of the task being executed IS a refactor
- When finding a standard not being followed in a repo, tell the user which standard it is, and which standard the repo uses instead if there is one. Do not record it in the README.md or in `docs/`.

### Line Length
- Try to keep as much code on one line as possible when it helps readability. Modern programming environments and display hardware can handle far more than what many code formatters will try to enforce.
- Do not arbitrarily restrict code to an arbitrary number of characters per line.
- Over 300 characters per line is acceptable especially when it is a single statement, like a long string making up a single error message
- Methods with many parameters, especially with long names, can be moved onto multiple lines to help improve readability,
at the discretion of the programmer
- Agents ONLY: perform a review of code and remove unnecessary formatting after generating it.

### Namespaces & Type Naming
- Public Type names should always match the File Name
- Types should be singular whenever possible (for example: Order.cs instead of Orders.cs)
    - Related nested classes can share the same file as a class that contains them, when they will not be used separately from that containing class
        - For example:
            - Orders.cs may contain an Order
- Namespaces should always match up with Directory folders 
    - For instance, given this directory structure:
    ```text
        root/
        └── [ProjectName]/
            └── Functions/
                ├── TimerTriggers/
                │   └── SomeTimerFunctions.cs
                └── SomeHttpFunctions.cs
    ```
    - SomeHttpFunctions.cs should :
        - Contain a single public class: SomeHttpFunctions
        - Have the namespace [ProjectName].Functions
    - SomeTimerFunctions.cs should:
        - Contain a single public class: SomeTimerFunctions
        - Have the namespace [ProjectName].Functions.TimerTriggers
    - Avoid fully qualifying namespaces in code unless it would create an ambiguous using statement

### Method Parameters
- Callers MUST supply all available inputs the contract requires, including values that can be null, unless they do not have access to such an object.
    - Do not create a null object solely to fulfill this requirement.
- Give a parameter a default only when omission has defined behavior. Use a nullable parameter when null is a supported input the method handles.
- Use strings for identifiers whose format carries meaning, such as employee IDs with leading zeros.

### Method Responsibilities
- Keep the steps of one operation together. Extract a helper ONLY when it has a separate responsibility or serves multiple callers.

### Variable Naming
- Instantiate with 'var' whenever possible to help readability
- Properties should be PascalCase
    - Like this:  
        ```csharp
        public string Name {get; set;}
        ```
- Local variables should be camelCase
    - Like this:  
        ```csharp
        var sqlConnection = new SqlConnection();
        ```
- Method Parameters should be camelCase
    - Like this:  
        ```csharp
        public void DoWork(string param1, int param2)
         ```
- Use underscores '_' at the beginning of a variable to indicate an injected dependency
    - Like this:  
        ```csharp
        private readonly ILogger _logger;  
        public static Constructor(ILogger logger) { _logger = logger; }
        ```
- Follow the IInterface naming convention when creating an interface.
    - Like this:  
        ```csharp
        public interface ISomeInterface
        ```
    - NOT this:  
        ```csharp
        public interface SomeInterface
        ```
- When creating a property/instance of a non-primitive type:
    - If it is the only version of that type within the current scope
        - It should be named for it's type singularly:  
            ```csharp 
            public Order Order { get; set; }
            var someClass = new SomeClass();
            ``` 
    - If it is the only List, IEnumerable, or other collection of that type
        - It should be named for the type as a plural:  
            ```csharp
            public List\<Order\> Orders { get; set; }
            var someClasses = new List\<SomeClass\>();
            ```
- When creating an instance of an Interface, do not use the "Interface 'I'" as part of the variable name:
    - Like this: 
        ```csharp
        public class SomeClass: ISomeClass {}  
        /* ^ somewhere earlier */  
        public void Constructor(ISomeClass someClass)
        ```
- Do NOT shorten type names
    - DO this: 
        ```csharp
        var azureAppConfigurationEndpoint = ApplicationConfigurationExtensions.GetAzureAppConfigurationEndpoint(Environment.GetEnvironmentVariable);
        var httpRequestData = new HttpRequestData();
        var sqlDataClient = new SqlDataClient();
        var someType = new SomeType();
        ```
    - NOT this: 
        ```csharp
        var endpoint = ApplicationConfigurationExtensions.GetAzureAppConfigurationEndpoint(Environment.GetEnvironmentVariable);
        var request = new HttpRequestData();
        var cleint = new SqlDataClient();
        var type = new SomeType();
        ```
- DO shorten exception names to the first letter of each word with ex appended to the end based on the type of exception
    - DO this: 
        ```csharp
        catch(JsonException jex) {}
        catch(Exception ex) {}
        catch(UndeniableErrorException ueex) {}
        ```
    - NOT this: 
        ```csharp
        catch(JsonException jsonException) {}
        catch(Exception exception) {}
        catch(UndeniableErrorException undeniableErrorException) {}
        ```
- When there are two non-primitive types within the same scope, use a '_Descriptor' to help provide additional context
    - Like this: 
        ```csharp
        var sqlDataClient_DCDB = new SqlDataClient();
        var sqlDataClient_CommonInformation = new SqlDataClient();
        ```
- Sensical Naming: Each name that is chosen should be as verbose as is necessary to provide the reviewer of a section of code as complete of a picture of what is going on within the method as possible. When looking at a logic service call, it shouldn't be confusing what is happening in 4-5 nested other service calls, and if we use full length descriptive names it will help make code make sense locally, and we won't have to trace a bunch of logic across multiple files and/or repositories to make sense of what is going on.

### Constants
- Hard-coded strings are just as valid as a hard-coded constant when checked into source, but constants reduce readability so **avoid using a constant whenever possible**.
- Constants are a good idea only when there are multiple uses of a string that necessarily must be identical
- If a constant cannot be avoided
    - try to name string constants exactly how their value is. For instance:  

        ```csharp
        //Good
        public const string spAPI_SomeStoredProc = "spAPI_SomeStoredProc"
        public const string COMMON_INFORMATION = "COMMON_INFORMATION"
        
        //Bad
        public const string spAPISomeStoredProc = "spAPI_SomeStoredProc"
        public const string ProcedureName = "spAPI_SomeStoredProc"
        public const string COMMONINFORMATION = "COMMON_INFORMATION"
        public const string COMMON_DBNAME = "COMMON_INFORMATION"
        ```
    - use all capitals with underscores to signal a constant for other variable types, to help avoid confusion. PascalCase is reserved for object members, camelCase for local variables, and _camelCase for injected dependencies:

        ```csharp
        //Good
        public const double MAX_WEIGHT = 999999.99; 
        public const float MAX_HEIGHT = 999999.99f; 
        
        //Bad
        public const double maxWeight = 999999.99; 
        public const double _maxWeight = 999999.99; 
        public const double MaxWeight = 999999.99; 
        public const float maxHeight = 999999.99f; 
        public const float _maxHeight = 999999.99f; 
        public const float MaxHeight = 999999.99f; 
        ``` 

### Code-owned values

- Initialize fixed defaults on their property declarations. Construct objects that hold code-owned settings in the consuming constructor.
- Use static helpers for fixed lookup tables defined in source.

### Stored Procedures Calls
- Stored Procedure names should always be hard coded unless they should be turned into constants, following the previously stated rules for constants.
- new stored procedures should be prefixed with spAPI_ if they are being called by an API

### Interfaces
- Interface method names should be in PascalCase
- Only tiny interfaces with the expectation of having a single implementation should be in the same file as their implementation
    - Name these files for the implementation, not the interface.
    - EXAMPLE:
    ```csharp
    //ResponseMiddlewareOptions.cs
    namespace ProjectName.Middleware.Responses
    {
        public interface IResponseMiddlewareOptions
        {
            public bool LoggingEnabled { get; set; }
        }

        public class ResponseMiddlewareOptions : IResponseMiddlewareOptions
        {
            public bool LoggingEnabled { get; set; } = false;
        }
    }
    ```

    ### Inheritance
    - Generally it's best to avoid using abstract classes unless it fits the problem space extremely well