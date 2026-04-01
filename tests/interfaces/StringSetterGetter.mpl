"String"            use
"control"           use
"implicitInterface" use

StringSetterGetter: [{
  setString: {
    input: String Ref;
    out: ();
  };
  getString: {
    out: String Ref;
  };
}] implicitInterface;
