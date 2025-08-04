--- TRANSACTION ---

--- VERSION 1 ---
Create procedure AddCommentMark
	@comid INT,
	@userid INT,
	@mark INT
as
Begin
	Begin Transaction CommentMark

		insert into CommentRating(IdComment, IdUser, Mark)
		Values (@comid, @userid, @mark)

		If (@@ERROR != 0)
		Begin
			Print 'Insert into CommentRating failed.'
			Rollback transaction CommentMark
			Return
		End

		Update Comments
		Set Rating = (
			Select Cast(Sum(Mark) as float) / Count(*) from CommentRating
			Where IdComment = @comid)

		Where Id = @comid

		If (@@ERROR != 0)
		Begin
			Print 'Update of comment rating failed.'
			Rollback transaction CommentMark
			Return
		End

		Update Users
		Set Rating = (
			Select Cast(Sum(Rating) as Float) / Count(*) from Comments
			Where IdUser = Users.Id)
		Where Id = (Select IdUser from Comments Where Id = @comid)

		If (@@ERROR != 0)
		Begin
			Print 'Update of user rating (comment) failed.'
			Rollback transaction CommentMark
			Return
		End

	Commit transaction CommentMark
	Print 'Comment rating and user rating updated successfully.'
End

Select Id, Rating from Comments where Id = 2
Select Id, LoginName, Rating from Users where Id = (Select IdUser from Comments where Id = 2)
Select * from CommentRating where IdComment = 2 AND IdUser = 2

Exec AddCommentMark @comid = 2, @userid = 1, @mark = 5

Exec AddCommentMark @comid = 2, @userid = 2, @mark = 5

--- VERSION 1 ---
Create procedure AddPostMark
	@postid INT,
	@userid INT,
	@mark INT
as
Begin
	Begin transaction PostMark

	If NOT EXISTS (Select 1 from Posts where Id = @postid)
	Begin
		Print 'Post does not exist.'
		Rollback transaction PostMark
		Return
	End

	If NOT EXISTS (Select 1 from Users where Id = @userid)
	Begin
		Print 'User does not exist.'
		Rollback transaction PostMark
		Return
	End

	If EXISTS (
		Select 1 from PostRating where IdPost = @postid and IdUser = @userid)

	Begin
		Print 'This user has already rated this post.'
		Rollback transaction PostMark
		Return
	End

	Insert into PostRating(IdPost, IdUser, Mark)
	Values (@postid, @userid, @mark)

	If (@@ERROR != 0)
	Begin
		Print 'Insert into PostRating failed.'
		Rollback transaction PostMark
		Return
	End

	Update Posts
	Set Rating = (
		Select Cast(Sum(Mark) as float) / Count(*)
		from PostRating where IdPost = @postid)
	Where Id = @postid

	If (@@ERROR != 0)
	Begin
		Print 'Update of post rating failed.'
		Rollback transaction PostMark
		Return
	End

	Update Users
	Set Rating = (
		Select Cast(Sum(Rating) as float) / Count(*) from Posts
		Where IdUser = Users.Id)
	Where Id = (Select IdUser from Posts Where Id = @postid)

	If (@@ERROR != 0)
	Begin
		Print 'Update of user rating (post) failed.'
		Rollback transaction PostMark
		Return
	End

	Commit transaction PostMark
	Print 'Post rating and user rating updated successfully.'
End

Select * from Posts where Id = 2
Select * from Users where Id = 3

Exec AddPostMark @postid = 2, @userid = 3, @mark = 5

--- VERSION 2 ---
Create procedure AddOrUpdatePostMark
	@postid INT,
	@userid INT,
	@mark INT
as
Begin
	Set Nocount on
	Begin transaction PostMark

	If EXISTS (
		Select 1 from PostRating where IdPost = @postid and IdUser = @userid)

	Begin
		Update PostRating
		Set Mark = @mark
		Where IdPost = @postid and IdUser = @userid
	End
	Else
	Begin
		Insert into PostRating(IdPost, IdUser, Mark)
		Values (@postid, @userid, @mark)
	End

	If (@@ERROR != 0)
	Begin
		Print 'Insert or update into PostRating failed.'
		Rollback transaction PostMark
		Return
	End

	Update Posts
	Set Rating = (
		Select Cast(Sum(Mark) as float) / Count(*) from PostRating
		Where IdPost = @postid)
	Where Id = @postid

	If (@@ERROR != 0)
	Begin
		Print 'Update of post rating failed.'
		Rollback transaction PostMark
		Return
	End

	Update Users
	Set Rating = (
		Select Cast(Sum(Rating) as float) / Count(*) from Posts
		Where IdUser = Users.Id)
	Where Id = (Select IdUser from Posts Where Id = @postid)

	If (@@ERROR != 0)
	Begin
		Print 'Update of user rating (post) failed.'
		Rollback transaction PostMark
		Return
	End

	Commit transaction PostMark
	Print 'Post mark added or updated, and ratings recalculated.'
End

--- Evvelceden verilmeyibse insert olunacaq:
Exec AddOrUpdatePostMark @postid = 2, @userid = 3, @mark = 5

--- Sonradan eyni user eyni posta ferqli mark verirse update olunacaq: 
Exec AddOrUpdatePostMark @postid = 2, @userid = 3, @mark = 7

--- Version 2 ---
Create procedure AddOrUpdateCommentMark
	@comid INT,
	@userid INT,
	@mark INT
as
Begin
	Set Nocount on
	Begin transaction CommentMark

	If EXISTS (
		Select 1 from CommentRating where IdComment = @comid and IdUser = @userid)

	Begin
		Update CommentRating
		Set Mark = @mark
		Where IdComment = @comid and IdUser = @userid
	End
	Else
	Begin
		Insert into CommentRating(IdComment, IdUser, Mark)
		Values (@comid, @userid, @mark)
	End

	If (@@ERROR != 0)
	Begin
		Print 'Insert or update into CommentRating failed.'
		Rollback transaction CommentMark
		Return
	End

	Update Comments
	Set Rating = (
		Select Cast(Sum(Mark) as float) / Count(*) from CommentRating
		Where IdComment = @comid)
	Where Id = @comid

	If (@@ERROR != 0)
	Begin
		Print 'Update of comment rating failed.'
		Rollback transaction CommentMark
		Return
	End

	Update Users
	Set Rating = (
		Select Cast(Sum(Rating) as float) / Count(*) from Comments
		Where IdUser = Users.Id)
	Where Id = (Select IdUser from Comments Where Id = @comid)

	If (@@ERROR != 0)
	Begin
		Print 'Update of user rating (comment) failed.'
		Rollback transaction CommentMark
		Return
	End

	Commit transaction CommentMark
	Print 'Comment mark added or updated, and ratings recalculated.'
End

Exec AddOrUpdateCommentMark @comid = 1, @userid = 2, @mark = 6

Exec AddOrUpdateCommentMark @comid = 1, @userid = 2, @mark = 8
