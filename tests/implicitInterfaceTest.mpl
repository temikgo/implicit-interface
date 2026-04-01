"Array"     use
"HashTable" use
"String"    use
"algorithm" use
"control"   use

"tests/implementations/Counter"       use
"tests/implementations/IntHolder"     use
"tests/implementations/StringHolder"  use
"tests/implementations/VowelRemover"  use
"tests/interfaces/Callable"           use
"tests/interfaces/IntSetterGetter"    use
"tests/interfaces/Processor"          use
"tests/interfaces/StringSetterGetter" use

ImplicitInterfaceTestSuite: {
  SCHEMA_NAME: virtual "ImplicitInterfaceTestSuite";

  baseTest: [
    testResult: String;

    holder: IntSetterGetter;
    IntHolder IntSetterGetter.wrap @holder set

    1 holder.setInt
    value: holder.getInt;
    1 value = ~ [
      ("holder.getInt returned " value ", expected 1") assembleString !testResult
    ] when

    2 holder.setInt
    value: holder.getInt;
    2 value = ~ [
      ("holder.getInt returned " value ", expected 1") assembleString !testResult
    ] when

    @testResult
  ];

  dataMoveTest: [
    testResult: String;

    obj: StringHolder;
    "str" toString @obj.setString

    holder: StringSetterGetter;
    @obj StringSetterGetter.wrap @holder set

    value: holder.getString;
    "str" value = ~ [
      ("holder.getString returned " value ", expected 'str'") assembleString !testResult
    ] when

    value: obj.getString;
    value.size 0 = ~ [
      ("obj.getString returned " value ", expected empty string") assembleString !testResult
    ] when

    @testResult
  ];

  multipleInstancesTest: [
    testResult: String;

    holder1: IntSetterGetter;
    holder2: IntSetterGetter;
    IntHolder IntSetterGetter.wrap @holder1 set
    IntHolder IntSetterGetter.wrap @holder2 set

    1 holder1.setInt
    2 holder2.setInt
    value1: holder1.getInt;
    value2: holder2.getInt;
    1 value1 = ~ [
      ("holder1.getInt returned " value1 ", expected 1") assembleString !testResult
    ] when
    2 value2 = ~ [
      ("holder2.getInt returned " value2 ", expected 2") assembleString !testResult
    ] when

    @testResult
  ];

  multipleImplementTest: [
    testResult: String;

    holder: VowelRemover StringSetterGetter.wrap;
    processor: VowelRemover Processor.wrap;

    "str" toString holder.setString
    value: holder.getString;
    "str" value = ~ [
      ("holder.getString returned " value ", expected 'str'") assembleString !testResult
    ] when

    result: "No more vowels 4 YOU" toString processor.process;
    "N mr vwls 4 " result = ~ [
      ("processor.process returned " result ", expected 'N mr vwls 4 '") assembleString !testResult
    ] when

    @testResult
  ];

  callableTest: [
    testResult: String;

    counter: Counter Callable.wrap;

    value: counter;
    1 value = ~ [
      ("counter (CALL) returned " value ", expected 1") assembleString !testResult
    ] when

    value: counter;
    2 value = ~ [
      ("counter (CALL) returned " value ", expected 2") assembleString !testResult
    ] when

    @testResult
  ];

  arrayTest: [
    testResult: String;

    arr: StringSetterGetter Array;

    holder: StringHolder StringSetterGetter.wrap;
    vowelRemover: VowelRemover StringSetterGetter.wrap;

    @holder @arr.append
    @vowelRemover @arr.append

    "str" toString 0 arr.at .setString
    value: 0 arr.at .getString;
    "str" value = ~ [
      ("holder.getString returned " value ", expected 'str'") assembleString !testResult
    ] when

    "str" toString 1 arr.at .setString
    value: 1 arr.at .getString;
    "str" value = ~ [
      ("vowelRemover.getString returned " value ", expected 'str'") assembleString !testResult
    ] when

    @testResult
  ];

  hashtableTest: [
    testResult: String;

    ht: Int32 StringSetterGetter HashTable;

    holder: StringHolder StringSetterGetter.wrap;
    vowelRemover: VowelRemover StringSetterGetter.wrap;

    1 @holder @ht.insert
    2 @vowelRemover @ht.insert

    "str" toString 1 ht.find.value .setString
    value: 1 ht.find.value .getString;
    "str" value = ~ [
      ("holder.getString returned " value ", expected 'str'") assembleString !testResult
    ] when

    "str" toString 2 ht.find.value .setString
    value: 2 ht.find.value .getString;
    "str" value = ~ [
      ("vowelRemover.getString returned " value ", expected 'str'") assembleString !testResult
    ] when

    @testResult
  ];
};
