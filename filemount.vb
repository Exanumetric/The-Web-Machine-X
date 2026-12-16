Option Strict On
Option Explicit On

Imports System
Imports System.Linq
Imports System.Text

Namespace WebMachineX

    Public Module SystemCore

        Public Function Welcome() As String
            Return "Welcome to The Web Machine X v0.3"
        End Function

        Public Function Square(value As Integer) As Long
            Return CLng(value) * value
        End Function

        Public Function IsEven(value As Integer) As Boolean
            Return value Mod 2 = 0
        End Function

        Public Function Clamp(value As Integer,
                              minimum As Integer,
                              maximum As Integer) As Integer
            If minimum > maximum Then
                Throw New ArgumentException(
                    "Minimum cannot exceed maximum.")
            End If
            Return Math.Max(minimum, Math.Min(value, maximum))
        End Function

        Public Function ReverseText(value As String) As String
            If value Is Nothing Then
                Throw New ArgumentNullException(NameOf(value))
            End If

            Dim chars As Char() = value.ToCharArray()
            Array.Reverse(chars)
            Return New String(chars)
        End Function

        Public Function RepeatText(value As String,
                                   count As Integer) As String
            If count < 0 Then
                Throw New ArgumentOutOfRangeException(NameOf(count))
            End If

            Return String.Concat(
                Enumerable.Repeat(value, count))
        End Function

    End Module

End Namespace

Public Module main
    Public Sub Main()
        Console.WriteLine(WebMachineX.SystemCore.Welcome())
    End Sub
End Module
