using System;

class Program
{
    static void Main()
    {
        Console.WriteLine("Hello, World!");
        
        string name = "User";
        int age = 25;
        
        Console.WriteLine($"My name is {name} and I am {age} years old.");
        
        int sum = Add(10, 20);
        Console.WriteLine($"Sum: {sum}");
    }
    
    static int Add(int a, int b)
    {
        return a + b;
    }
}