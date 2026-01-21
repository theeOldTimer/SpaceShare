import 'models/models.dart'; // This is crucial to find 'MyUser'
//this file will be an abstract class that we will call 
//user repositorty the class that we will call within 
//our app, the methods addd here we will call inside our 
//bloc. all methods will be defined here and how to return thm
abstract class UserRepository {
  //all these methods cannot be implmented within the abstract class but the firebase repo class 
  //checking authentication of user on realtime
  Stream<MyUser?> get user;
//sign up method that returns a future of my user and takes
//two prameters 
  Future<MyUser> signUp(MyUser myUser, String password); // Capital S
  //set user date takes myUser and takes nothing
  Future<void> setUserData(MyUser user);
  
  Future<void> signIn(String email, String password); 
  // Capital S and fixed 'signin' to 'signIn'

  Future<void> logOut();
  }
