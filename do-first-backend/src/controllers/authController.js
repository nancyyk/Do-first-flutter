const supabase = require('../config/supabase');

exports.register = async (req, res) => {
  try {
    
    const { email, password, name } = req.body;

    if (!email || !password) {
      return res.status(400).json({
        error: "Email dan password wajib"
      });
    }

    const { data, error } = await supabase.auth.signUp({
      email,
      password
    });

    if (error) {
      console.log("REGISTER ERROR:", error.message);
      return res.status(400).json({
        error: error.message
      });
    }

    if (data?.user) {
      const { error: profileError } = await supabase
        .from('profiles')
        .insert([
          {
            id: data.user.id,
            email: data.user.email,
            full_name: name || data.user.email.split('@')[0] // 🔥 FIX UTAMA
          }
        ]);

      if (profileError) {
        console.log("PROFILE INSERT ERROR:", profileError.message);
      }
    }

    res.json({
      message: "Register berhasil",
      user: data.user
    });

  } catch (err) {
    console.log("SERVER ERROR:", err.message);
    res.status(500).json({
      error: err.message
    });
  }
};


exports.login = async (req, res) => {
  try {
    const { email, password } = req.body;

    const { data, error } =
      await supabase.auth.signInWithPassword({
        email,
        password
      });

    if (error) {
      console.log("LOGIN ERROR:", error.message);
      return res.status(400).json({
        error: error.message
      });
    }

    res.json(data.session);

  } catch (err) {
    console.log("SERVER ERROR:", err.message);
    res.status(500).json({ error: err.message });
  }
};


exports.getMe = async (req, res) => {
  try {
    const user = req.user;

    const { data, error } = await supabase
      .from('profiles')
      .select('*')
      .eq('id', user.id)
      .single();

    if (error) {
      return res.status(400).json({
        error: error.message
      });
    }

    res.json({
      user: data
    });

  } catch (err) {
    console.log("ME ERROR:", err.message);
    res.status(500).json({
      error: err.message
    });
  }
};

exports.updateProfile = async (req, res) => {
  try {
    const user = req.user;
    const { full_name, avatar_url } = req.body;

    if (!full_name && !avatar_url) {
      return res.status(400).json({ error: "Nothing to update" });
    }

    const updateData = {};
    if (full_name) updateData.full_name = full_name;
    if (avatar_url) updateData.avatar_url = avatar_url;

    const { data, error } = await supabase
      .from('profiles')
      .update(updateData)
      .eq('id', user.id)
      .select()
      .single();

    if (error) {
      return res.status(400).json({ error: error.message });
    }

    res.json({
      message: "Profile updated successfully",
      profile: data
    });

  } catch (err) {
    console.log("UPDATE PROFILE ERROR:", err.message);
    res.status(500).json({ error: err.message });
  }
};