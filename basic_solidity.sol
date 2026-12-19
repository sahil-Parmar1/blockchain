
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;


contract BasicSolidity {



    uint256 public myNumber = 100;
    int256 public myInteger = -50;
    bool public isActive = true;
    string public myName = "Sahil";
    address public myAddress;
    bytes32 public myBytes32;


    uint256 public defaultUint;
    bool public defaultBool;
    string public defaultString;
    address public defaultAddress;



    struct Student {
        uint256 rollNo;
        string name;
        bool isPassed;
    }

    Student public student;


    uint256[] public numbers;


    uint256[5] public fixedNumbers;



    mapping(uint256 => string) public studentNames;


    constructor() {
        myAddress = msg.sender;
        myBytes32 = bytes32("Solidity");

        student = Student(1, "Sahil", true);
    }



    function store(uint256 _number) public {
        myNumber = _number;
    }



    function retrieve() public view returns (uint256) {
        return myNumber;
    }



    function addition(uint256 a, uint256 b)
        public
        pure
        returns (uint256)
    {
        return a + b;
    }



    function setName(string memory _name) public {
        myName = _name;
    }



    function addNumber(uint256 _number) public {
        numbers.push(_number);
    }

  

    function setFixedNumber(uint256 index, uint256 value) public {
        require(index < 5, "Invalid index");
        fixedNumbers[index] = value;
    }



    function addStudent(uint256 _rollNo, string memory _name) public {
        studentNames[_rollNo] = _name;
    }



    function setStudent(
        uint256 _rollNo,
        string memory _name,
        bool _isPassed
    ) public {
        student = Student(_rollNo, _name, _isPassed);
    }



    function getArrayLength() public view returns (uint256) {
        return numbers.length;
    }



    function removeLastNumber() public {
        require(numbers.length > 0, "Array is empty");
        numbers.pop();
    }



    function deleteStudent(uint256 _rollNo) public {
        delete studentNames[_rollNo];
    }
}
